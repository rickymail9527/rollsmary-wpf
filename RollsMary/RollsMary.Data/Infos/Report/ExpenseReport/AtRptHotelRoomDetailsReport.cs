using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// Hotel Room Printout
    /// </summary>
    public class AtRptHotelRoomDetailsReport : BaseActiveReport, IActiveReport {

        public AtRptHotelRoomDetailsReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            int pRowId = 0;
            if (__valCollect["pRowId"] is string) if (!Int32.TryParse(__valCollect["pRowId"].ToString(), out pRowId)) return null;

            ReportInfo _info = new ReportInfo();
            List<GetHotelRoomDetailsByRowIdResult> _recList = _info.GetHotelRoomDetailsByRowId(pRowId).ToList<GetHotelRoomDetailsByRowIdResult>();

            if (_recList.Count() > 0) {
                if (_recList.Count() <= 0)
                    return null;

                if (_recList[0].wPrtRow != null) {
                    int _prtRow;
                    Int32.TryParse(_recList[0].wPrtRow.ToString(), out _prtRow);
                    int _numOfEmptyRow = _prtRow - 1;
                    if (_numOfEmptyRow > 0) {
                        for (int idx = 0; idx < _numOfEmptyRow; idx++) {
                            _recList.Insert(0, new GetHotelRoomDetailsByRowIdResult());
                        }
                    }
                }

                AtRptHotelRoomPrintout rptHotelRoomPrintout = new AtRptHotelRoomPrintout();
                rptHotelRoomPrintout.SetParam(_recList);
                rptHotelRoomPrintout.DataSource = _recList;

                rptHotelRoomPrintout.Run(false);

                rptHotelRoomPrintout.Document.Printer.PrinterSettings.FromPage = 1;
                rptHotelRoomPrintout.Document.Printer.PrinterSettings.ToPage = 1;
                rptHotelRoomPrintout.Document.Print(false, true);
                try {
                    return ExportPDF(rptHotelRoomPrintout.Document);
                }
                catch (Exception ex) {
                    // SysUtil.WriteEvtLog("error", "ActiveReport-rMarkerReport ExportPDF", ex);
                    AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                    return EmptyPDFDocument;
                }
            }
            else {
                return PrintNotRecord();
            }
        }
    }
}