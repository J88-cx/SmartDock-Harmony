import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { DesktopLayoutSnapshot } from '../model/DesktopModels';

const STORE_NAME = 'smartdock_layout';
const SNAPSHOT_KEY = 'desktop_snapshot_v1';

export class DesktopLayoutStore {
  async load(context: common.Context, fallback: DesktopLayoutSnapshot): Promise<DesktopLayoutSnapshot> {
    const snapshot = await this.loadOptional(context);
    return snapshot ?? fallback;
  }

  async loadOptional(context: common.Context): Promise<DesktopLayoutSnapshot | undefined> {
    const store = await preferences.getPreferences(context, { name: STORE_NAME });
    const raw = await store.get(SNAPSHOT_KEY, '');

    if (typeof raw !== 'string' || raw.length === 0) {
      return undefined;
    }

    try {
      const parsed = JSON.parse(raw) as DesktopLayoutSnapshot;
      if (!this.isValidSnapshot(parsed)) {
        return undefined;
      }
      return parsed;
    } catch {
      return undefined;
    }
  }

  async save(context: common.Context, snapshot: DesktopLayoutSnapshot): Promise<void> {
    const store = await preferences.getPreferences(context, { name: STORE_NAME });
    await store.put(SNAPSHOT_KEY, JSON.stringify(snapshot));
    await store.flush();
  }

  private isValidSnapshot(snapshot: DesktopLayoutSnapshot): boolean {
    return Array.isArray(snapshot.dockApps) &&
      Array.isArray(snapshot.desktopApps) &&
      Array.isArray(snapshot.widgets) &&
      snapshot.columns > 0 &&
      snapshot.rows > 0;
  }
}
