import {
  RightPanelWidgetItem,
  RightWidgetCategory,
  RightWidgetInsetFractions,
  RightWidgetProviderProfile
} from '../model/DesktopModels';

const ZERO_INSETS: RightWidgetInsetFractions = {
  left: 0,
  top: 0,
  right: 0,
  bottom: 0
};

export class RightWidgetProviderProfiles {
  private static readonly profiles: RightWidgetProviderProfile[] = [
    {
      id: 'bilibili_feed_card',
      packageNames: [
        'tv.danmaku.bili',
        'tv.danmaku.bilibilihd',
        'com.bilibili.app.in',
        'com.bilibili.app.blue'
      ],
      widgetCategory: RightWidgetCategory.ThirdPartyNative,
      fixedInsetsFractions: {
        left: 0,
        top: 0.032,
        right: 0,
        bottom: 0.032
      },
      surfaceFillColor: '#FFFFFF',
      allowDetectedAutoFill: false,
      maxAutoFillScale: 1.08,
      maxAutoFillSideFraction: 0.08,
      minSpanX: 2,
      maxSpanX: 999,
      minSpanY: 2,
      maxSpanY: 999
    },
    {
      id: 'music_wide_player',
      packageNames: [
        'com.tencent.qqmusic',
        'com.netease.cloudmusic',
        'com.kugou.android',
        'cn.kuwo.player',
        'cmccwm.mobilemusic'
      ],
      widgetCategory: RightWidgetCategory.ThirdPartyNative,
      fixedInsetsFractions: {
        left: 0.018,
        top: 0.028,
        right: 0.018,
        bottom: 0.028
      },
      allowDetectedAutoFill: true,
      maxAutoFillScale: 1.12,
      maxAutoFillSideFraction: 0.06,
      minSpanX: 4,
      maxSpanX: 999,
      minSpanY: 1,
      maxSpanY: 2
    }
  ];

  static find(provider: string, item?: RightPanelWidgetItem): RightWidgetProviderProfile | undefined {
    return RightWidgetProviderProfiles.profiles.find((profile: RightWidgetProviderProfile) => {
      const packageMatched = profile.packageNames.some((packageName: string) => {
        return provider.startsWith(packageName + '/');
      });
      if (!packageMatched) {
        return false;
      }
      if (item === undefined) {
        return true;
      }
      return item.spanX >= profile.minSpanX &&
        item.spanX <= profile.maxSpanX &&
        item.spanY >= profile.minSpanY &&
        item.spanY <= profile.maxSpanY;
    });
  }
}
