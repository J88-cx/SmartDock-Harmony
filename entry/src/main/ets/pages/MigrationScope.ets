import { MigrationCapability } from '../model/DesktopModels';
import { SmartDockHomeState } from '../viewmodel/SmartDockHomeState';

const HOME_STATE = new SmartDockHomeState();

@Entry
@Component
struct MigrationScope {
  build() {
    Column() {
      Row() {
        Button('Back')
          .height(38)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })

        Text('Migration Scope')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F7F7F8')
          .margin({ left: 16 })
      }
      .width('100%')
      .padding({ left: 22, right: 22, top: 18, bottom: 12 })

      List({ space: 12 }) {
        ForEach(HOME_STATE.migrationCapabilities, (item: MigrationCapability) => {
          ListItem() {
            Column() {
              Row() {
                Text(item.title)
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#F7F7F8')
                  .layoutWeight(1)

                Text(this.statusLabel(item.status))
                  .fontSize(12)
                  .fontColor(this.statusColor(item.status))
              }

              Text(item.androidSource)
                .fontSize(13)
                .fontColor('#AAB2C0')
                .margin({ top: 10 })

              Text(item.harmonyTarget)
                .fontSize(13)
                .fontColor('#C8D0DC')
                .margin({ top: 6 })
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(18)
            .borderRadius(16)
            .backgroundColor('#1B2028')
            .border({ width: 1, color: '#2B3441' })
          }
        }, (item: MigrationCapability) => item.id)
      }
      .layoutWeight(1)
      .padding({ left: 22, right: 22, bottom: 24 })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#111318')
  }

  private statusLabel(status: string): string {
    if (status === 'ready') {
      return 'Ready';
    }
    if (status === 'verify') {
      return 'Verify';
    }
    return 'Deferred';
  }

  private statusColor(status: string): string {
    if (status === 'ready') {
      return '#7DD3FC';
    }
    if (status === 'verify') {
      return '#FBBF24';
    }
    return '#9CA3AF';
  }
}
