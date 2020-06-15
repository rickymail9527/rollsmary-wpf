using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class ExpenseTypeLst : OptionLstBase {
        public ExpenseTypeLst() {
            if (Options == null) {
                var repository = new CRMReportRepository();
                var response = repository.GetExpenseType(new GetExpenseTypeRt { pStatus = 'A', pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    Options = new List<Option> {
                        new Option { Title = string.Empty, Key = "0" }
                    };
                    Options.AddRange(response.wLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }));
                }
            }
        }
    }
}
