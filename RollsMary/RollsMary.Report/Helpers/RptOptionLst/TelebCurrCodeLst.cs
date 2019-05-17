using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class TelebCurrCodeLst : OptionLstBase {
        public TelebCurrCodeLst() {
            if (Options == null) {
                //Options = Share.Global.OptionLst.CurrCodeLst.OptionsAll;
                List<Option> _lst = new List<Option>();
                int _wCompNo = LoginInfo.wCompNo;
                _lst.Add(new Option() { Key = "", Title = Lang.txtAll });
                SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));
                Options = _lst;
            }
        }
    }
}
