using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst.Remittance {
    public class RecStatusOptLst {

        private static List<Option> __lst = new List<Option>();
        static RecStatusOptLst() {

            __lst.Add(new Option() { Key = "0", Title = Lang.txtAll });
            __lst.Add(new Option() { Key = "3", Title = Lang.txtRemittanceTran });
            __lst.Add(new Option() { Key = "7", Title = Lang.Action_Refund } );

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
