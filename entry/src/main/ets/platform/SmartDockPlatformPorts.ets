import { common, StartOptions, Want } from '@kit.AbilityKit';
import bundle from '@ohos.bundle';
import wantConstant from '@ohos.ability.wantConstant';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import { DockAppModel } from '../model/DesktopModels';

interface LaunchApplicationInfo {
  readonly label: string;
  readonly name: string;
}

interface LaunchAbilityInfo {
  readonly bundleName: string;
  readonly name: string;
  readonly label: string;
  readonly moduleName: string;
  readonly applicationInfo: LaunchApplicationInfo;
}

export enum DockSurfaceCapability {
  NativeWindow = 'nativeWindow',
  InlineLauncher = 'inlineLauncher',
  Unsupported = 'unsupported'
}

export interface LaunchRequest {
  bundleName: string;
  abilityName?: string;
  moduleName?: string;
  deviceId?: string;
  displayId?: number;
  windowMode?: number;
  windowRect?: LaunchWindowRect;
  parameters?: Record<string, Object>;
}

export interface LaunchWindowRect {
  left: number;
  top: number;
  width: number;
  height: number;
}

export interface AppCatalogPort {
  listLaunchableApps(): Promise<DockAppModel[]>;
}

export interface AppLaunchPort {
  launch(request: LaunchRequest): Promise<boolean>;
}

export interface DockSurfacePort {
  capability(): DockSurfaceCapability;
  show(): Promise<boolean>;
  hide(): Promise<boolean>;
}

export interface WidgetHostPort {
  canHostThirdPartyWidgets(): boolean;
}

export interface WallpaperPickerPort {
  selectImage(): Promise<string>;
}

export interface SystemSettingsPort {
  openDisplaySettings(): Promise<boolean>;
  openApplicationDetails(bundleName: string): Promise<boolean>;
}

export class EmptyAppCatalogPort implements AppCatalogPort {
  async listLaunchableApps(): Promise<DockAppModel[]> {
    return [];
  }
}

export class StaticAppCatalogPort implements AppCatalogPort {
  private readonly apps: DockAppModel[];

  constructor(apps: DockAppModel[]) {
    this.apps = apps;
  }

  async listLaunchableApps(): Promise<DockAppModel[]> {
    return this.apps;
  }
}

export class HarmonyAppCatalogPort implements AppCatalogPort {
  async listLaunchableApps(): Promise<DockAppModel[]> {
    const want: Want = {
      action: wantConstant.Action.ACTION_HOME,
      entities: [wantConstant.Entity.ENTITY_HOME]
    };

    try {
      const abilityInfos: LaunchAbilityInfo[] = await bundle.queryAbilityByWant(
        want,
        bundle.BundleFlag.GET_ABILITY_INFO_WITH_APPLICATION
      );
      const mapped = abilityInfos
        .filter((item: LaunchAbilityInfo) => item.bundleName.length > 0 && item.name.length > 0)
        .map((item: LaunchAbilityInfo): DockAppModel => this.mapAbilityInfo(item));
      return this.uniqueAndSort(mapped);
    } catch {
      return [];
    }
  }

  private mapAbilityInfo(info: LaunchAbilityInfo): DockAppModel {
    const bundleName = info.bundleName;
    const abilityName = info.name;
    const label = this.bestLabel(info);
    const id = `${bundleName}/${abilityName}`;

    return {
      id,
      name: label,
      bundleName,
      abilityName,
      moduleName: info.moduleName.length > 0 ? info.moduleName : undefined,
      accent: this.accentFor(id),
      pinned: false,
      running: false
    };
  }

  private bestLabel(info: LaunchAbilityInfo): string {
    if (info.label.length > 0) {
      return info.label;
    }
    if (info.applicationInfo.label.length > 0) {
      return info.applicationInfo.label;
    }
    if (info.applicationInfo.name.length > 0) {
      return info.applicationInfo.name;
    }
    return info.bundleName;
  }

  private uniqueAndSort(apps: DockAppModel[]): DockAppModel[] {
    const seen = new Set<string>();
    const unique: DockAppModel[] = [];
    apps.forEach((app: DockAppModel) => {
      const key = `${app.bundleName}/${app.abilityName ?? ''}`;
      if (seen.has(key)) {
        return;
      }
      seen.add(key);
      unique.push(app);
    });
    return unique.sort((left: DockAppModel, right: DockAppModel) => left.name.localeCompare(right.name));
  }

  private accentFor(value: string): string {
    const palette = ['#4E8DF7', '#26A69A', '#FF8A65', '#B388FF', '#EC407A', '#66BB6A', '#FFA726', '#5C6BC0'];
    let hash = 0;
    for (let index = 0; index < value.length; index += 1) {
      hash = ((hash * 31) + value.charCodeAt(index)) & 0x7fffffff;
    }
    return palette[hash % palette.length];
  }
}

export class DeferredAppLaunchPort implements AppLaunchPort {
  async launch(request: LaunchRequest): Promise<boolean> {
    return request.bundleName.length > 0 && false;
  }
}

export class HarmonyAppLaunchPort implements AppLaunchPort {
  private readonly context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async launch(request: LaunchRequest): Promise<boolean> {
    if (request.bundleName.length === 0) {
      return false;
    }

    const want: Want = {
      bundleName: request.bundleName
    };

    if (request.abilityName !== undefined && request.abilityName.length > 0) {
      want.abilityName = request.abilityName;
    }
    if (request.moduleName !== undefined && request.moduleName.length > 0) {
      want.moduleName = request.moduleName;
    }
    if (request.deviceId !== undefined && request.deviceId.length > 0) {
      want.deviceId = request.deviceId;
    }
    if (request.parameters !== undefined) {
      want.parameters = request.parameters;
    }

    const options: StartOptions = {};
    if (request.displayId !== undefined) {
      options.displayId = request.displayId;
    }
    if (request.windowMode !== undefined) {
      options.windowMode = request.windowMode;
    }
    if (request.windowRect !== undefined) {
      options.windowLeft = request.windowRect.left;
      options.windowTop = request.windowRect.top;
      options.windowWidth = request.windowRect.width;
      options.windowHeight = request.windowRect.height;
    }

    try {
      await this.context.startAbility(want, options);
      return true;
    } catch {
      return false;
    }
  }
}

export class HarmonyWallpaperPickerPort implements WallpaperPickerPort {
  async selectImage(): Promise<string> {
    const picker = new photoAccessHelper.PhotoViewPicker();
    const options = new photoAccessHelper.PhotoSelectOptions();
    options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    options.maxSelectNumber = 1;

    const result = await picker.select(options);
    if (result.photoUris.length === 0) {
      return '';
    }
    return result.photoUris[0];
  }
}

export class HarmonySystemSettingsPort implements SystemSettingsPort {
  private readonly context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async openDisplaySettings(): Promise<boolean> {
    const settingsBundleName = 'com.huawei.hmos.settings';
    const settingsModuleName = 'phone_settings';
    const settingsAbilityName = 'com.huawei.hmos.settings.MainAbility';
    const candidates: Want[] = [
      {
        bundleName: settingsBundleName,
        moduleName: settingsModuleName,
        abilityName: settingsAbilityName
      },
      {
        bundleName: settingsBundleName
      }
    ];

    for (const candidate of candidates) {
      try {
        await this.context.startAbility(candidate);
        return true;
      } catch {
      }
    }
    return false;
  }

  async openApplicationDetails(bundleName: string): Promise<boolean> {
    if (bundleName.length === 0) {
      return false;
    }

    const settingsBundleName = 'com.huawei.hmos.settings';
    const settingsModuleName = 'phone_settings';
    const settingsAbilityName = 'com.huawei.hmos.settings.MainAbility';
    const candidates: Want[] = [
      {
        action: wantConstant.Action.ACTION_APPLICATION_DETAILS_SETTINGS,
        uri: `package:${bundleName}`,
        parameters: {
          package: bundleName,
          bundleName
        }
      },
      {
        action: wantConstant.Action.ACTION_APPLICATION_DETAILS_SETTINGS,
        parameters: {
          package: bundleName,
          bundleName
        }
      },
      {
        bundleName: settingsBundleName,
        moduleName: settingsModuleName,
        abilityName: settingsAbilityName,
        parameters: {
          package: bundleName,
          bundleName
        }
      },
      {
        action: wantConstant.Action.ACTION_MANAGE_APPLICATIONS_SETTINGS
      }
    ];

    for (const candidate of candidates) {
      try {
        await this.context.startAbility(candidate);
        return true;
      } catch {
      }
    }
    return false;
  }
}

export class InlineDockSurfacePort implements DockSurfacePort {
  capability(): DockSurfaceCapability {
    return DockSurfaceCapability.InlineLauncher;
  }

  async show(): Promise<boolean> {
    return true;
  }

  async hide(): Promise<boolean> {
    return true;
  }
}

export class DeferredWidgetHostPort implements WidgetHostPort {
  canHostThirdPartyWidgets(): boolean {
    return false;
  }
}
