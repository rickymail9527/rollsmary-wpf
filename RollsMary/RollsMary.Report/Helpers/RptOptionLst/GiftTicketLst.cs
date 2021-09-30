using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class GiftTicketLst : OptionLstBase {
        public GiftTicketLst() {
            //var rpt = new ReportInfo();
            //List<GetRptGiftTicketLstResult> _lst = rpt.GetRptGiftTicketLst();
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                if (LoginInfo.wIsOperateNewDbFlow) {
                    if (SysInfo.RptGiftTicketLst.Count > 0) {
                        SysInfo.RptGiftTicketLst.ToList().ForEach(s => Options.Add(new Option() { Key = s.Key, Title = s.Title }));
                    }
                }
            }
        }
    }
}