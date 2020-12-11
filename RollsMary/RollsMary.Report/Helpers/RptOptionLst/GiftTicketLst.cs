using RollsMary.Base.Helpers;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Data.Infos;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class GiftTicketLst : OptionLstBase {
        public GiftTicketLst() {
            var rpt = new ReportInfo();
            List<GetRptGiftTicketLstResult> _lst = rpt.GetRptGiftTicketLst();
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                if (_lst.Count > 0) {
                    foreach (var item in _lst) {
                        Options.Add(new Option() { Key = item.RowID.ToString(), Title = item.Name });
                    }
                }
            }
        }
    }
}