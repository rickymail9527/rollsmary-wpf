using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// HotelRoomReserved
    /// ExportAtRptHotelRoomReserved
    /// </summary>
    public class AtRptHotelRoomReservedReport : BaseActiveReport, IActiveReport {

        public AtRptHotelRoomReservedReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            var _info = new ReportInfo();
            List<GetRptHotelRoomReservedResult> _HotelRoomLst = _info.GetRptHotelRoomReserved(pCompNo, pDate).ToList();

            try {
                //if (_wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).Any()) {
                //    pCompaniesStr = string.Join(",", _wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                //}
                pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
            }
            catch (Exception) {
                //{"Invalid column name 'wSmsStaff'.\r\nInvalid column name 'wRoomId'.\r\nInvalid column name 'wTel'."}
            }

            if (_HotelRoomLst.Count() > 0) {
                AtRptHotelRoomReserved rptHotel = new AtRptHotelRoomReserved();

                if (!__isMacauTime) {
                    foreach (GetRptHotelRoomReservedResult _rec in _HotelRoomLst) {
                        if (_rec.wRoomBookDt != null) {
                            _rec.wRoomBookDt = ((DateTime)_rec.wRoomBookDt).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wRoomBookDt).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wRoomBookDt)) ? 1 : 0);
                        }
                    }
                }
                rptHotel.DataSource = _HotelRoomLst;
                rptHotel.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompNo", Value = pCompNo.ToString(), PromptUser = false });
                rptHotel.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(ConstantString.STR_DATE), PromptUser = false });
                rptHotel.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = pCompaniesStr, PromptUser = false });
                rptHotel.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });

                rptHotel.Run(false);

                return ExportPDF(rptHotel.Document);
            }
            else {
                PrintNotRecord();
            }
            return EmptyPDFDocument;
        }
    }
}