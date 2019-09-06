using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class DeptRoomEventLst : OptionLstBase {
        public DeptRoomEventLst() {
            if (Options == null) {
                var _repository = new CRMReportRepository();
                var _rp = _repository.GetEventLst(new GetEventLstRt { pLangCd = LoginInfo.wUsrSysLang });
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    Options = new List<Option> { new Option { Title = string.Empty, Key = "0" } };
                    Options.AddRange(_rp.wLst.Select(item => new Option { Key = item.RowID.ToString(), Title = item.wName }));
                }
            }
        }
    }
}
