import { RightPanelWidgetItem } from '../model/DesktopModels';

interface GridCell {
  page: number;
  cellX: number;
  cellY: number;
}

const MAX_PROFILE_REPACK_PAGES = 100;

export class RightPanelWidgetLayoutEngine {
  static fitToGrid(
    items: RightPanelWidgetItem[],
    columns: number,
    rows: number,
    forceRepack: boolean = false
  ): RightPanelWidgetItem[] {
    const safeColumns = Math.max(1, columns);
    const safeRows = Math.max(1, rows);
    const occupiedByPage = new Map<number, boolean[][]>();
    const fittedItems: RightPanelWidgetItem[] = [];
    const ordered = items.slice().sort((left: RightPanelWidgetItem, right: RightPanelWidgetItem) => {
      const pageDelta = Math.max(0, left.page) - Math.max(0, right.page);
      if (pageDelta !== 0) {
        return pageDelta;
      }
      const rowDelta = left.cellY - right.cellY;
      if (rowDelta !== 0) {
        return rowDelta;
      }
      const columnDelta = left.cellX - right.cellX;
      if (columnDelta !== 0) {
        return columnDelta;
      }
      return left.id.localeCompare(right.id);
    });

    ordered.forEach((item: RightPanelWidgetItem) => {
      const spanX = RightPanelWidgetLayoutEngine.clampInt(item.spanX, 1, safeColumns);
      const spanY = RightPanelWidgetLayoutEngine.clampInt(item.spanY, 1, safeRows);
      const defaultSpanX = RightPanelWidgetLayoutEngine.clampInt(item.defaultSpanX, 1, safeColumns);
      const defaultSpanY = RightPanelWidgetLayoutEngine.clampInt(item.defaultSpanY, 1, safeRows);
      const preferredPage = Math.max(0, item.page);
      const preferredCellX = RightPanelWidgetLayoutEngine.clampInt(item.cellX, 0, Math.max(0, safeColumns - spanX));
      const preferredCellY = RightPanelWidgetLayoutEngine.clampInt(item.cellY, 0, Math.max(0, safeRows - spanY));

      let placement: GridCell | undefined = undefined;
      if (!forceRepack &&
        RightPanelWidgetLayoutEngine.canPlace(
          occupiedByPage,
          preferredPage,
          preferredCellX,
          preferredCellY,
          spanX,
          spanY,
          safeColumns,
          safeRows
        )) {
        placement = {
          page: preferredPage,
          cellX: preferredCellX,
          cellY: preferredCellY
        };
      }

      if (placement === undefined) {
        placement = RightPanelWidgetLayoutEngine.findAvailableCell(
          occupiedByPage,
          preferredPage,
          spanX,
          spanY,
          safeColumns,
          safeRows
        );
      }

      if (placement === undefined) {
        return;
      }

      RightPanelWidgetLayoutEngine.occupy(
        occupiedByPage,
        placement.page,
        placement.cellX,
        placement.cellY,
        spanX,
        spanY,
        safeColumns,
        safeRows
      );

      fittedItems.push({
        id: item.id,
        appWidgetId: item.appWidgetId,
        provider: item.provider,
        page: placement.page,
        cellX: placement.cellX,
        cellY: placement.cellY,
        spanX,
        spanY,
        defaultSpanX,
        defaultSpanY,
        opacity: item.opacity,
        cornerRadiusVp: item.cornerRadiusVp,
        locked: item.locked,
        widgetCategory: item.widgetCategory,
        surfaceOwnership: item.surfaceOwnership
      });
    });

    return fittedItems;
  }

  private static findAvailableCell(
    occupiedByPage: Map<number, boolean[][]>,
    startPage: number,
    spanX: number,
    spanY: number,
    columns: number,
    rows: number
  ): GridCell | undefined {
    let page = Math.max(0, startPage);
    for (let pageIndex = 0; pageIndex < MAX_PROFILE_REPACK_PAGES; pageIndex += 1) {
      for (let row = 0; row <= rows - spanY; row += 1) {
        for (let column = 0; column <= columns - spanX; column += 1) {
          if (RightPanelWidgetLayoutEngine.canPlace(
            occupiedByPage,
            page,
            column,
            row,
            spanX,
            spanY,
            columns,
            rows
          )) {
            return {
              page,
              cellX: column,
              cellY: row
            };
          }
        }
      }
      page += 1;
    }
    return undefined;
  }

  private static canPlace(
    occupiedByPage: Map<number, boolean[][]>,
    page: number,
    cellX: number,
    cellY: number,
    spanX: number,
    spanY: number,
    columns: number,
    rows: number
  ): boolean {
    if (cellX < 0 || cellY < 0) {
      return false;
    }
    if (cellX + spanX > columns || cellY + spanY > rows) {
      return false;
    }

    const cells = RightPanelWidgetLayoutEngine.pageCells(occupiedByPage, page, columns, rows);
    for (let row = cellY; row < cellY + spanY; row += 1) {
      for (let column = cellX; column < cellX + spanX; column += 1) {
        if (cells[row][column]) {
          return false;
        }
      }
    }
    return true;
  }

  private static occupy(
    occupiedByPage: Map<number, boolean[][]>,
    page: number,
    cellX: number,
    cellY: number,
    spanX: number,
    spanY: number,
    columns: number,
    rows: number
  ): void {
    const cells = RightPanelWidgetLayoutEngine.pageCells(occupiedByPage, page, columns, rows);
    for (let row = cellY; row < cellY + spanY; row += 1) {
      for (let column = cellX; column < cellX + spanX; column += 1) {
        cells[row][column] = true;
      }
    }
  }

  private static pageCells(
    occupiedByPage: Map<number, boolean[][]>,
    page: number,
    columns: number,
    rows: number
  ): boolean[][] {
    const existing = occupiedByPage.get(page);
    if (existing !== undefined) {
      return existing;
    }

    const cells: boolean[][] = [];
    for (let row = 0; row < rows; row += 1) {
      const rowCells: boolean[] = [];
      for (let column = 0; column < columns; column += 1) {
        rowCells.push(false);
      }
      cells.push(rowCells);
    }
    occupiedByPage.set(page, cells);
    return cells;
  }

  private static clampInt(value: number, minValue: number, maxValue: number): number {
    return Math.max(minValue, Math.min(maxValue, Math.round(value)));
  }
}
