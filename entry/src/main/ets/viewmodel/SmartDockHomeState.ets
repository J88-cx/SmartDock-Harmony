import {
  DesktopAppGridItem,
  DesktopLayoutSnapshot,
  DesktopPageModel,
  DesktopWidgetModel,
  DockAppModel,
  MigrationCapability,
  SmartDockLayoutMode
} from '../model/DesktopModels';

export class SmartDockHomeState {
  readonly desktopColumns: number = 8;
  readonly desktopRows: number = 5;

  readonly dockApps: DockAppModel[] = [
    { id: 'files', name: 'Files', bundleName: 'ohos.samples.files', accent: '#4E8DF7', pinned: true, running: true },
    { id: 'browser', name: 'Browser', bundleName: 'ohos.samples.browser', accent: '#26A69A', pinned: true, running: false },
    { id: 'gallery', name: 'Gallery', bundleName: 'ohos.samples.gallery', accent: '#FF8A65', pinned: true, running: true },
    { id: 'settings', name: 'Settings', bundleName: 'com.huawei.hmos.settings', accent: '#B388FF', pinned: true, running: false }
  ];

  readonly desktopApps: DesktopAppGridItem[] = [
    { id: 'app:files', appKey: 'files', page: 0, cellX: 0, cellY: 0, spanX: 1, spanY: 1 },
    { id: 'app:browser', appKey: 'browser', page: 0, cellX: 1, cellY: 0, spanX: 1, spanY: 1 },
    { id: 'app:gallery', appKey: 'gallery', page: 0, cellX: 2, cellY: 0, spanX: 1, spanY: 1 },
    { id: 'app:settings', appKey: 'settings', page: 0, cellX: 3, cellY: 0, spanX: 1, spanY: 1 }
  ];

  readonly widgets: DesktopWidgetModel[] = [
    {
      id: 'widget:weather',
      provider: 'smartdock.weather',
      title: 'Weather',
      subtitle: 'Harmony card placeholder',
      page: 0,
      cellX: 5,
      cellY: 0,
      spanX: 3,
      spanY: 2,
      defaultSpanX: 3,
      defaultSpanY: 2,
      opacity: 0.9,
      cornerRadiusVp: 20,
      locked: false,
      accent: '#4E8DF7'
    },
    {
      id: 'widget:tasks',
      provider: 'smartdock.today',
      title: 'Today',
      subtitle: 'Calendar and task card placeholder',
      page: 0,
      cellX: 5,
      cellY: 2,
      spanX: 3,
      spanY: 2,
      defaultSpanX: 3,
      defaultSpanY: 2,
      opacity: 0.9,
      cornerRadiusVp: 20,
      locked: false,
      accent: '#26A69A'
    }
  ];

  readonly migrationCapabilities: MigrationCapability[] = [
    {
      id: 'launcher',
      title: 'Launcher shell',
      androidSource: 'LauncherActivity / DesktopLauncherActivity / TabletLauncherActivity',
      harmonyTarget: 'UIAbility + ArkUI pages',
      status: 'ready'
    },
    {
      id: 'dock',
      title: 'Dock surface',
      androidSource: 'DockService + WindowManager overlay',
      harmonyTarget: 'Window ability adapter to be verified',
      status: 'verify'
    },
    {
      id: 'widgets',
      title: 'Right panel widgets',
      androidSource: 'AppWidgetHost / AppWidgetManager',
      harmonyTarget: 'HarmonyOS Forms or SmartDock native cards',
      status: 'blocked'
    }
  ];

  buildPage(page: number): DesktopPageModel {
    return {
      page,
      columns: this.desktopColumns,
      rows: this.desktopRows,
      apps: this.desktopApps.filter((item: DesktopAppGridItem) => item.page === page),
      widgets: this.widgets.filter((item: DesktopWidgetModel) => item.page === page)
    };
  }

  buildPageFromItems(page: number, desktopApps: DesktopAppGridItem[], widgets: DesktopWidgetModel[]): DesktopPageModel {
    return {
      page,
      columns: this.desktopColumns,
      rows: this.desktopRows,
      apps: desktopApps.filter((item: DesktopAppGridItem) => item.page === page),
      widgets: widgets.filter((item: DesktopWidgetModel) => item.page === page)
    };
  }

  appForKey(appKey: string, apps: DockAppModel[] = this.dockApps): DockAppModel | undefined {
    return apps.find((item: DockAppModel) => item.id === appKey || item.bundleName === appKey);
  }

  dockFromCatalog(apps: DockAppModel[]): DockAppModel[] {
    return apps.slice(0, 5).map((item: DockAppModel, index: number): DockAppModel => {
      return {
        id: item.id,
        name: item.name,
        bundleName: item.bundleName,
        abilityName: item.abilityName,
        moduleName: item.moduleName,
        userId: item.userId,
        accent: item.accent,
        pinned: index < 4,
        running: false
      };
    });
  }

  desktopGridFromCatalog(apps: DockAppModel[], maxCount: number = 16): DesktopAppGridItem[] {
    return apps.slice(0, maxCount).map((item: DockAppModel, index: number): DesktopAppGridItem => {
      return {
        id: `app:${item.id}`,
        appKey: item.id,
        page: Math.floor(index / (this.desktopColumns * this.desktopRows)),
        cellX: index % this.desktopColumns,
        cellY: Math.floor(index / this.desktopColumns),
        spanX: 1,
        spanY: 1
      };
    });
  }

  createSnapshot(): DesktopLayoutSnapshot {
    const maxDesktopPage = this.desktopApps.reduce((maxPage: number, item: DesktopAppGridItem) => {
      return Math.max(maxPage, item.page);
    }, 0);
    return {
      layoutMode: SmartDockLayoutMode.Desktop,
      columns: this.desktopColumns,
      rows: this.desktopRows,
      pageCount: Math.max(1, maxDesktopPage + 1),
      currentPage: 0,
      homePage: 0,
      reservedEmptyPages: '',
      dockApps: this.dockApps,
      desktopApps: this.desktopApps,
      widgets: this.widgets,
      updatedAt: Date.now()
    };
  }
}
