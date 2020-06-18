using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class FerryRouteLst : OptionLstBase {
        public FerryRouteLst() {
            if (Options == null) {
                var repository = new CRMReportRepository();
                var response = repository.GetRouteLst(new GetRouteLstRt { pStatus = "A", pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                if (response.msg.Equals("OK") && response.wLst?.Length > 0) {
                    Options = new List<Option> {
                        new Option { Title = string.Empty, Key = " " }
                    };
                    Options.AddRange(
                        response.wLst.Where(item => item.wVehicle.ToLower().Equals("ferry"))
                                     .Select(item => new Option { Title = item.wRouteFromCode + " - " + item.wRouteFrom + "<->" + item.wRouteToCode + " - " + item.wRouteTo, Key = item.RowID.ToString() })
                        );
                }
            }
        }
    }
}
