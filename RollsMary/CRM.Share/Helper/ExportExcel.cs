using GemBox.Spreadsheet;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.IO;

namespace CRM.Share.Helper {

    public class ExportExcel {

        public ExportExcel() {
        }

        public void ExportToExcel(string TemplatePath, Dictionary<string, string> pDataItems, bool pIsGrid, Int16 pFromColumn, Int16 pRowNumber, DataTable PDataTable, string pFileName) {
            try {
                //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
                SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2

                ExcelFile ef = ExcelFile.Load(TemplatePath);
                ExcelWorksheet ws = ef.Worksheets[0];
                int row, column;

                // Find cells with placeholder text and set their values.
                foreach (KeyValuePair<string, string> items in pDataItems) {
                    if (ws.Cells.FindText(items.Key, true, true, out row, out column))
                        ws.Cells[row, column].Value = items.Value;
                }

                //If we need to insert the Grid in the report
                if (pIsGrid) {
                    row = pRowNumber;
                    ws.Rows.InsertCopy(row, PDataTable.Rows.Count, ws.Rows[row]);

                    // Fill inserted rows with sample data.
                    var random = new Random();
                    int rowCount = 0;
                    foreach (DataRow dr in PDataTable.Rows) {
                        ExcelRow currentRow = ws.Rows[row + rowCount++];
                        for (int ColCount = 0; ColCount < PDataTable.Columns.Count; ColCount++) {
                            currentRow.Cells[pFromColumn + ColCount].Value = dr[ColCount].ToString();
                        }
                    }
                }

                string _exportedFilePath = System.IO.Path.Combine(PathUtils.CurrentPath(), @"ExportedExcel\");
                if (!Directory.Exists(_exportedFilePath))
                    Directory.CreateDirectory(_exportedFilePath);

                // Calculate formulas in worksheet.
                string _filename = pFileName + "_" + DateTime.Now.ToString("yyyy_MM_dd_HH_mm_ss") + ".xlsx";
                ef.Save(_exportedFilePath + _filename);
                Process.Start(_exportedFilePath + _filename);
            } catch (IOException ioex) {
                //Handle exception and need to send proper message;
                throw ioex;
            } catch (Exception ex) {
                //Handle exception and need to send proper message;
                throw ex;
            }
        }
    }
}