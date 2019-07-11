using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;
namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class CompanyLst : OptionLstBase {
        public CompanyLst() {
            if (Options == null) {
                var _rt = new GetCompanyLstRt() {
                    bIp = LoginInfo.wCurrentIp
                };
                var _repository = new CRMReportRepository();
                var _rp = _repository.GetCompanyLst(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    Options = _rp.wLst.Where(item => item.wCompNo > 0).GroupBy(item => new { item.wCName, item.wCompNo }).Select(item => new Option { Title = item.Key.wCName, Key = item.Key.wCompNo.ToString() }).ToList();
                }
            }
        }
    }
}
