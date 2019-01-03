using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Report.Helpers.RptOptionLst {
    public class FerryRouteLst : OptionLstBase {
        public FerryRouteLst() {
            if (Options == null) {
                var repository = new ShareRepository();
                var response = repository.GetRoute(new GetRouteRt { pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A" });
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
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
