using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Pit {

    public class RequestActionLst {
        private static List<Option> _lst = new List<Option>();
        /*        
        動作
        CASH 		- 現金
        NNCHIP 		- 籌碼
        REPAYMENT 	- 還款
        MTHINTEREST - 存月息
        CAPITAL 	- 存股本
        FREEZE 		- 凍M
	    */

        static RequestActionLst() {
            _lst.Add(new Option() { Key = "CASH", Title = Lang.txtCASH_action });
            _lst.Add(new Option() { Key = "NNCHIP", Title = Lang.txtNNCHIP_action });
            _lst.Add(new Option() { Key = "REPAYMENT", Title = Lang.txtRepayment_action });
            _lst.Add(new Option() { Key = "MTHINTEREST", Title = Lang.txtMthinterest_action });
            _lst.Add(new Option() { Key = "CAPITAL", Title = Lang.txtCapital_action });
            _lst.Add(new Option() { Key = "FREEZE", Title = Lang.txtFreeze_action });
        }

        public static List<Option> Options { get { return _lst; } }
       
    }
}