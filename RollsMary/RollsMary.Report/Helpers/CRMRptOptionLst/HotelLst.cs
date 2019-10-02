using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class HotelLst : OptionLstBase {
        public HotelLst() {
            if (Options == null) {
                var _rt = new GetHotel_ReportRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = int.MaxValue
                };
                var _repository = new CRMReportRepository();
                var _rp = _repository.GetHotel(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    Options = _rp.wLst.Select(item => new Option { Key = item.RowID.ToString(), Title = item.wName }).ToList();
                }
            }
        }
    }
}
