using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    //因為Logout后登入不同的公司, 不能Refresh,所以不能從Share來讀取
    //public class TelbAgentWalletCurrCodeLst {
    //    private static List<Option> _lst = new List<Option>();
    //    private static List<Option> _lstAll = new List<Option>();

    //    static TelbAgentWalletCurrCodeLst() {
    //        int _wCompNo = LoginInfo.wCompNo;
    //        SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));
    //        _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
    //        _lstAll.AddRange(_lst);

    //    }

    //    public static List<Option> Options {
    //        get {
    //            return _lst;
    //        }
    //    }

    //    public static List<Option> OptionsAll {
    //        get {
    //            return _lstAll;
    //        }
    //    }
    //}
}