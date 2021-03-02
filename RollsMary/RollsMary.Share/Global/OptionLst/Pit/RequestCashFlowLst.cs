using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Pit {

    public class RequestCashFlowLst {
        private static List<Option> _lst = new List<Option>();
        /*
        資金流
        CHIPB   - 存卡
        CHIPI   - 存單
        IOU     - Marker
        CASH    - 現金
	    */

        static RequestCashFlowLst() {
            _lst.Add(new Option() { Key = "CHIPB", Title = Lang.txtCHIPB_CashFlow });
            _lst.Add(new Option() { Key = "CHIPI", Title = Lang.txtCHIPI_CashFlow });
            _lst.Add(new Option() { Key = "IOU", Title = Lang.txtIOU_CashFlow });
            _lst.Add(new Option() { Key = "CASH", Title = Lang.txtCASH_CashFlow });
        }

        public static List<Option> Options { get { return _lst; } }
       
    }
}