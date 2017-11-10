using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.RequestModels.Report;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Drawing;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class ServiceCounterLogReport : ExcelReport, IExcelReport {
        public ServiceCounterLogReport(NameValueCollection valueCollection) : base(valueCollection) { }

        public Tuple<string, byte[]> Export() {
            string msg = "OK";
            byte[] buffer = null;
            string templateXlsx = "CounterLogRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            int rowNumber = 0;
            int rowIDSC = 0;
            int rowIDPE = 0;
            int rowIDOPE = 0;
            int rowIDSE = 0;
            int rowIDUE = 0;

            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var @params = this.ValueCollection;
                if (@params?.AllKeys.Any() != true) {
                    msg = "There is no params.";
                } else if (!@params.AllKeys.Contains("pReport") || string.IsNullOrWhiteSpace(@params["pReport"])) {
                    msg = "The param of {pReport} is required.";
                } else if (!@params.AllKeys.Contains("pLangCode") || string.IsNullOrWhiteSpace(@params["pLangCode"])) {
                    msg = "The param of {pLangCode} is required.";
                } else if (!@params.AllKeys.Contains("pCompMainNo") || !@params["pCompMainNo"].IsNumber()) {
                    msg = "The param of {pCompMainNo} is empty or invalid";
                } else {
                    //Execl 绘画
                    var sheet = excel.Worksheets[0];
                    sheet.Cells.GetSubrangeAbsolute(0, 0, 0, 3).Merged = true;
                    sheet.Cells.GetSubrangeAbsolute(0, 0, 0, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    sheet.Cells.GetSubrangeAbsolute(0, 0, 0, 3).Value = Lang.typeSERVICE_COUNTER_LOGBOOK_Core + DateTime.Now.Date.ToString("yyyy/MM/dd");
                    sheet.Cells.GetSubrangeAbsolute(0, 0, 0, 3).Style.Font.Name = "宋体";
                    sheet.Cells.GetSubrangeAbsolute(0, 0, 0, 3).Style.Font.Size = 14 * 25;
                    sheet.Cells.GetSubrangeAbsolute(0, 0, 0, 3).Style.Font.Weight = ExcelFont.BoldWeight;

                    excel.Worksheets[0].Columns[0].Width = 800;
                    excel.Worksheets[0].Columns[1].Width = 400 * 20;
                    excel.Worksheets[0].Columns[1].AutoFit();
                    excel.Worksheets[0].Columns[2].Width = 200 * 20;
                    excel.Worksheets[0].Columns[2].AutoFit();
                    excel.Worksheets[0].Columns[3].Width = 40 * 20;
                    excel.Worksheets[0].Columns[3].AutoFit();

                    //場館
                    String pCounterRid = @params.AllKeys.Contains("pDebitCounter") ? @params["pDebitCounter"] : null;
                    //預訂日期開始
                    DateTime? pFDate = @params.AllKeys.Contains("pFDate") && @params["pFDate"].IsDateTime() ? DateTime.Parse(@params["pFDate"]).Date : DateTime.Now.Date;
                    //預訂日期結束
                    DateTime? pTDate = @params.AllKeys.Contains("pTDate") && @params["pTDate"].IsDateTime() ? DateTime.Parse(@params["pTDate"]).Date : DateTime.Now.Date;
                    //類別
                    string pType = @params.AllKeys.Contains("pType") ? @params["pType"] : null;

                    var pRt = new GetRpteCounterLogRt {
                        pCounterRid = pCounterRid,
                        pFromDt = pFDate,
                        pToDt = pTDate,
                        pType = pType,
                        pLangCode = string.IsNullOrEmpty(pLangCode) ? "zh-tw" : pLangCode
                    };
                    GetRptCounterLogResult[] list = new ExcelReportInfo().GetRpteCounterLog(pRt, ref msg);
                    if (list != null)
                        foreach (GetRptCounterLogResult obj in list) {
                            if (new[] { "17", "15", "13", "14", "16" }.Contains(obj.wType)) {
                                rowIDSC++;
                                obj.RowId = rowIDSC;
                                this.ExportSugAndComplain(obj, ref excel, ref rowNumber);
                            } else if (new[] { "20", "21" }.Contains(obj.wType)) {
                                rowIDPE++;
                                obj.RowId = rowIDPE;
                                this.ExportPlaceEvents(obj, ref excel, ref rowNumber);
                            } else if (new[] { "25" }.Contains(obj.wType)) {
                                rowIDOPE++;
                                obj.RowId = rowIDOPE;
                                this.ExportOthersPlaceEvents(obj, ref excel, ref rowNumber);
                            } else if (new[] { "30" }.Contains(obj.wType)) {
                                rowIDSE++;
                                obj.RowId = rowIDSE;
                                this.ExportSecurityEvents(obj, ref excel, ref rowNumber);
                            } else if (new[] { "29" }.Contains(obj.wType)) {
                                rowIDUE++;
                                obj.RowId = rowIDUE;
                                this.ExportUnexpectedEvents(obj, ref excel, ref rowNumber);
                            } else if (new[] { "08" }.Contains(obj.wType)) {
                                //勾选了选择条件 -不达标
                                this.ExportOthersUnqualified(obj, ref excel, ref rowNumber);
                            } else if (new[] { "31" }.Contains(obj.wType)) {
                                BookingEvents(obj, ref excel, ref rowNumber);
                            }
                        }

                    if (pType.Contains("002")) {
                        GetRptVehicleUnqualifiedResult[] listVe = new ExcelReportInfo().GetRptVehicleUnqualified(pRt, ref msg);
                        if (listVe != null && listVe.Count() > 0) {
                            GetRptVehicleUnqualifiedResult obj = listVe[0];
                            this.ExportVehicleUnqualified(obj, ref excel, ref rowNumber);
                        }
                    }
                }
            }
            if (excel.Worksheets.Count > 1)
                excel.Worksheets[0].Delete();

            buffer = ExportExcelStream(excel);
            return new Tuple<string, byte[]>(msg, buffer);
        }

        #region 顧客建議及投訴
        public void ExportSugAndComplain(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wSugAndComplain;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(0, 0, 0));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(255, 255, 255);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus == "Y" ? Lang.global_txtAlready + Lang.global_txtComplete : Lang.global_txtInProgress;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Value = obj.wContent;
            workSheet.Rows[tmpRowNumber + 3].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 3;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime.ToString("g");

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion

        #region 場面事項
        public void ExportPlaceEvents(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wPlaceEvents;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(12, 52, 61));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(255, 255, 255);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus == "Y" ? Lang.global_txtAlready + Lang.global_txtComplete : Lang.global_txtInProgress;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = obj.wContent;
            workSheet.Rows[tmpRowNumber + 1].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = Lang.wAffectedAgent + ":" + obj.wRelateAgentName + obj.wRelatePersonName + "（" + obj.wRoleName + ")";
            workSheet.Rows[tmpRowNumber + 1].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime.ToString("g");

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion

        #region 不達標
        #region 車務不達標
        public void ExportVehicleUnqualified(GetRptVehicleUnqualifiedResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Value = Lang.wUnqualified;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.FillPattern.SetSolid(Color.FromArgb(201, 201, 201));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.Font.Color = Color.FromArgb(0, 0, 0);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 2, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = Lang.wVehicleUnqualified;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = "1";
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Value = Lang.txtDept_Vehicle;
            workSheet.Rows[tmpRowNumber].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Value = Lang.txtHandled;

            tmpRowNumber = ++tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 3).Value = string.Format(Lang.txtUnqualified, obj.MACOMPLETED, obj.MAFAILED, obj.MACAUCOMPLETED, obj.MACAUFAILED);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 3).Style.WrapText = true;
            workSheet.Rows[tmpRowNumber].Height = 60 * 20;
            //tmpRowNumber = ++tmpRowNumber;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Merged = true;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 1).Value = "經手人：程嘉淇";

            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Merged = true;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            //workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber, 3).Value = "2017/8/24 19:00";

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion
        #region 不達標-其他
        public void ExportOthersUnqualified(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wUnqualified;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(0, 0, 0));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(255, 255, 255);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Value = obj.wContent;
            //workSheet.Rows[tmpRowNumber + 3].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.WrapText = true;

            if (!string.IsNullOrEmpty(obj.wUsrName)) {
                tmpRowNumber = ++tmpRowNumber + 3;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime;
            } else {
                tmpRowNumber = ++tmpRowNumber + 3;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = obj.wDateTime;
            }
            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion
        #endregion

        #region 突發事項 
        public void ExportUnexpectedEvents(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wUnexpectedEvents;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(255, 0, 0));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(246, 246, 7);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus == "Y" ? Lang.global_txtAlready + Lang.global_txtComplete : Lang.global_txtInProgress;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = obj.wContent;
            workSheet.Rows[tmpRowNumber + 1].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = Lang.wAffectedAgent + ":" + obj.wRelateAgentName + obj.wRelatePersonName + "（" + obj.wRoleName + ")";
            workSheet.Rows[tmpRowNumber + 1].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime.ToString("g");

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion

        #region 保安部事項  
        public void ExportSecurityEvents(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wSecurityEvents;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(44, 235, 82));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(255, 255, 255);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus == "Y" ? Lang.global_txtAlready + Lang.global_txtComplete : Lang.global_txtInProgress;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = obj.wContent;
            workSheet.Rows[tmpRowNumber + 1].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Value = Lang.wAffectedAgent + ":" + obj.wRelateAgentName + obj.wRelatePersonName + "（" + obj.wRoleName + ")";
            workSheet.Rows[tmpRowNumber + 1].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime.ToString("g");

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion

        #region 其他場面事項
        public void ExportOthersPlaceEvents(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wOthersPlaceEvents;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(47, 110, 169));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(255, 255, 255);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus == "Y" ? Lang.global_txtAlready + Lang.global_txtComplete : Lang.global_txtInProgress;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Value = obj.wContent;
            workSheet.Rows[tmpRowNumber + 3].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 3;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime.ToString("g");

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion

        #region  訂務事項
        public void BookingEvents(GetRptCounterLogResult obj, ref ExcelFile excel, ref int rowNumber) {
            int tmpRowNumber = rowNumber;

            tmpRowNumber++;
            var workSheet = excel.Worksheets[0];
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Value = Lang.wBookingEvent;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.FillPattern.SetSolid(Color.FromArgb(139, 90, 0));
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.WrapText = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Color = Color.FromArgb(255, 255, 255);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.IsTextVertical = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber + 10, 0).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Value = obj.wTitle;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Name = "宋体";
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber, 2).Style.FillPattern.SetSolid(Color.FromArgb(212, 202, 170));

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).Value = obj.RowId.ToString();
            workSheet.Cells[tmpRowNumber, 3].Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 3, tmpRowNumber, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);

            tmpRowNumber++;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wRelateAgentName;
            workSheet.Rows[tmpRowNumber + 1].Height = 30 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.Font.Color = Color.FromArgb(66, 222, 69);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wLogStatus == "Y" ? Lang.global_txtAlready + Lang.global_txtComplete : Lang.global_txtInProgress;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = obj.wDeptName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Size = 14 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.WrapText = true;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wCounterName;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.WrapText = true;

            tmpRowNumber = ++tmpRowNumber + 1;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Value = obj.wContent;
            workSheet.Rows[tmpRowNumber + 3].Height = 150 * 20;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 3, 3).Style.WrapText = true;


            tmpRowNumber = ++tmpRowNumber + 3;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 1, tmpRowNumber + 1, 1).Value = Lang.global_txtActionCode + ":" + obj.wUsrName;

            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Merged = true;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).SetBorders(MultipleBorders.Outside | MultipleBorders.Right | MultipleBorders.Top | MultipleBorders.Left, Color.Black, LineStyle.Thin);
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 2, tmpRowNumber + 1, 3).Value = obj.wDateTime.ToString("g");

            tmpRowNumber = ++tmpRowNumber + 1;
            rowNumber = tmpRowNumber;
            workSheet.Cells.GetSubrangeAbsolute(tmpRowNumber, 0, tmpRowNumber, 3).Merged = true;
        }
        #endregion
    }
}
