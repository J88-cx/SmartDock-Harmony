import { DockAppModel } from '../model/DesktopModels';

export interface DrawerSearchIndex {
  displayNameLower: string;
  normalizedName: string;
  compactName: string;
  initials: string;
  section: string;
  sortKey: string;
  bundleNameLower: string;
  bundleCompact: string;
  nameTokens: string[];
  bundleTokens: string[];
}

export interface PreparedDrawerQuery {
  lowered: string;
  normalizedCompact: string;
  normalizedTokens: string[];
}

export interface DrawerSearchResult {
  app: DockAppModel;
  score: number;
}

export class AppDrawerSearchUtils {
  static readonly SECTION_LETTERS: string[] = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '#'
  ];

  static buildIndex(app: DockAppModel): DrawerSearchIndex {
    const displayName = app.name.trim().length > 0 ? app.name.trim() : app.bundleName;
    const displayNameLower = displayName.toLowerCase();
    const normalizedName = AppDrawerSearchUtils.normalizeForSearch(displayName);
    const nameTokens = AppDrawerSearchUtils.tokens(normalizedName);
    const compactName = nameTokens.join('');
    const initials = nameTokens.map((token: string): string => token.substring(0, 1)).join('');
    const normalizedBundle = AppDrawerSearchUtils.normalizeForSearch(app.bundleName);
    const bundleTokens = AppDrawerSearchUtils.tokens(normalizedBundle);
    const bundleCompact = bundleTokens.join('');
    const leadingSource = compactName.length > 0 ? compactName : bundleCompact;
    const leading = leadingSource.length > 0 ? leadingSource.substring(0, 1).toUpperCase() : '#';
    const section = AppDrawerSearchUtils.isAsciiLetter(leading) ? leading : '#';
    const sectionPrefix = section === '#' ? '1' : '0';
    const primarySortValue = leadingSource.length > 0 ? leadingSource : displayNameLower;

    return {
      displayNameLower,
      normalizedName,
      compactName,
      initials,
      section,
      sortKey: `${sectionPrefix}${section}${primarySortValue}`,
      bundleNameLower: app.bundleName.toLowerCase(),
      bundleCompact,
      nameTokens,
      bundleTokens
    };
  }

  static sortApps(apps: DockAppModel[]): DockAppModel[] {
    return apps.slice().sort((left: DockAppModel, right: DockAppModel): number => {
      const leftIndex = AppDrawerSearchUtils.buildIndex(left);
      const rightIndex = AppDrawerSearchUtils.buildIndex(right);
      const bySortKey = leftIndex.sortKey.localeCompare(rightIndex.sortKey);
      if (bySortKey !== 0) {
        return bySortKey;
      }
      const byNormalized = leftIndex.normalizedName.localeCompare(rightIndex.normalizedName);
      if (byNormalized !== 0) {
        return byNormalized;
      }
      return left.name.localeCompare(right.name);
    });
  }

  static availableSections(apps: DockAppModel[]): string[] {
    const sections: string[] = [];
    AppDrawerSearchUtils.sortApps(apps).forEach((app: DockAppModel) => {
      const section = AppDrawerSearchUtils.buildIndex(app).section;
      if (sections.indexOf(section) < 0) {
        sections.push(section);
      }
    });
    return sections;
  }

  static prepareQuery(query: string): PreparedDrawerQuery | undefined {
    const trimmed = query.trim();
    if (trimmed.length === 0) {
      return undefined;
    }

    // The fuzzy index is ASCII-only. Dropping non-ASCII query characters
    // would turn a mixed-language search into an unrelated Latin-only search.
    // Keep those queries on the raw, case-insensitive name/bundle matches.
    const normalizedTokens: string[] = /[^\x00-\x7F]/.test(trimmed) ? [] :
      AppDrawerSearchUtils.tokens(AppDrawerSearchUtils.normalizeForSearch(trimmed));
    return {
      lowered: trimmed.toLowerCase(),
      normalizedCompact: normalizedTokens.join(''),
      normalizedTokens
    };
  }

  static search(apps: DockAppModel[], query: string): DrawerSearchResult[] {
    const prepared = AppDrawerSearchUtils.prepareQuery(query);
    if (prepared === undefined) {
      return AppDrawerSearchUtils.sortApps(apps).map((app: DockAppModel): DrawerSearchResult => {
        return { app, score: 0 };
      });
    }

    const results: DrawerSearchResult[] = [];
    apps.forEach((app: DockAppModel) => {
      const score = AppDrawerSearchUtils.matchScore(AppDrawerSearchUtils.buildIndex(app), prepared);
      if (score === undefined) {
        return;
      }
      results.push({ app, score });
    });

    return results.sort((left: DrawerSearchResult, right: DrawerSearchResult): number => {
      if (left.score !== right.score) {
        return right.score - left.score;
      }
      if (left.app.name.length !== right.app.name.length) {
        return left.app.name.length - right.app.name.length;
      }
      return AppDrawerSearchUtils.buildIndex(left.app).sortKey.localeCompare(AppDrawerSearchUtils.buildIndex(right.app).sortKey);
    });
  }

  static matchesSection(app: DockAppModel, section: string): boolean {
    if (section.length === 0) {
      return true;
    }
    return AppDrawerSearchUtils.buildIndex(app).section === section;
  }

  private static matchScore(index: DrawerSearchIndex, prepared: PreparedDrawerQuery): number | undefined {
    let bestScore = -1;

    const consider = (condition: boolean, score: number): void => {
      if (condition && score > bestScore) {
        bestScore = score;
      }
    };

    const rawName = index.displayNameLower;
    const rawQuery = prepared.lowered;
    const normalizedQuery = prepared.normalizedCompact;

    consider(rawName === rawQuery, 1400);
    consider(rawName.startsWith(rawQuery), 1320 - Math.min(rawName.length, 120));
    const rawContainsIndex = rawName.indexOf(rawQuery);
    consider(rawContainsIndex >= 0, 960 - Math.min(Math.max(rawContainsIndex, 0), 120));
    const bundleContainsIndex = index.bundleNameLower.indexOf(rawQuery);
    consider(bundleContainsIndex >= 0, 760 - Math.min(Math.max(bundleContainsIndex, 0), 120));

    if (normalizedQuery.length > 0) {
      consider(index.compactName === normalizedQuery, 1380);
      consider(index.initials === normalizedQuery, 1360);
      consider(index.bundleCompact === normalizedQuery, 1280);
      consider(index.compactName.startsWith(normalizedQuery), 1300 - Math.min(index.compactName.length, 120));
      consider(index.initials.startsWith(normalizedQuery), 1260 - Math.min(index.initials.length, 26));
      consider(AppDrawerSearchUtils.tokenPrefixMatch(prepared.normalizedTokens, index.nameTokens), 1210);
      consider(AppDrawerSearchUtils.tokenPrefixMatch(prepared.normalizedTokens, index.bundleTokens), 860);

      const compactContainsIndex = index.compactName.indexOf(normalizedQuery);
      consider(compactContainsIndex >= 0, 920 - Math.min(Math.max(compactContainsIndex, 0), 120));
      const initialsContainsIndex = index.initials.indexOf(normalizedQuery);
      consider(initialsContainsIndex >= 0, 900 - Math.min(Math.max(initialsContainsIndex, 0), 26));
      consider(AppDrawerSearchUtils.isSubsequence(normalizedQuery, index.initials), 840);
      consider(AppDrawerSearchUtils.isSubsequence(normalizedQuery, index.compactName), 800);
    }

    return bestScore >= 0 ? bestScore : undefined;
  }

  private static tokenPrefixMatch(queryTokens: string[], candidateTokens: string[]): boolean {
    if (queryTokens.length === 0 || candidateTokens.length === 0) {
      return false;
    }

    let queryIndex = 0;
    let candidateIndex = 0;
    while (queryIndex < queryTokens.length && candidateIndex < candidateTokens.length) {
      if (candidateTokens[candidateIndex].startsWith(queryTokens[queryIndex])) {
        queryIndex += 1;
      }
      candidateIndex += 1;
    }
    return queryIndex === queryTokens.length;
  }

  private static isSubsequence(needle: string, haystack: string): boolean {
    if (needle.length === 0 || haystack.length === 0) {
      return false;
    }

    let needleIndex = 0;
    for (let index = 0; index < haystack.length; index += 1) {
      if (haystack.charAt(index) === needle.charAt(needleIndex)) {
        needleIndex += 1;
        if (needleIndex === needle.length) {
          return true;
        }
      }
    }
    return false;
  }

  private static tokens(value: string): string[] {
    return value.split(' ').filter((token: string): boolean => token.length > 0);
  }

  private static normalizeForSearch(value: string): string {
    let result = '';
    let previousWasSpace = true;
    const lower = value.toLowerCase();
    for (let index = 0; index < lower.length; index += 1) {
      const char = lower.charAt(index);
      if (AppDrawerSearchUtils.isAsciiLetter(char) || AppDrawerSearchUtils.isDigit(char)) {
        result += char;
        previousWasSpace = false;
      } else if (!previousWasSpace) {
        result += ' ';
        previousWasSpace = true;
      }
    }
    return result.trim();
  }

  private static isAsciiLetter(value: string): boolean {
    if (value.length === 0) {
      return false;
    }
    const code = value.charCodeAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  private static isDigit(value: string): boolean {
    if (value.length === 0) {
      return false;
    }
    const code = value.charCodeAt(0);
    return code >= 48 && code <= 57;
  }
}
