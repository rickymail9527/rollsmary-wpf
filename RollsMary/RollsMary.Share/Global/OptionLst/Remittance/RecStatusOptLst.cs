using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst.Remittance {
    public class RecStatusOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_all = new List<Option>();
        static RecStatusOptLst() {

            __lst.Add(new Option() { Key = "0", Title = Lang.txtAll });
            __lst.Add(new Option() { Key = "3", Title = Lang.txtRemittanceTran });
            __lst.Add(new Option() { Key = "7", Title = Lang.Action_Refund } );


            __lst_all.Add(new Option() { Key = "1", Title = Lang.txtRemittanceRecStatus_1 });
            __lst_all.Add(new Option() { Key = "2", Title = Lang.txtRemittanceRecStatus_2 });
            __lst_all.Add(new Option() { Key = "3", Title = Lang.txtRemittanceRecStatus_3 });
            __lst_all.Add(new Option() { Key = "4", Title = Lang.txtRemittanceRecStatus_4 });
            __lst_all.Add(new Option() { Key = "5", Title = Lang.txtRemittanceRecStatus_5 });
            __lst_all.Add(new Option() { Key = "6", Title = Lang.txtRemittanceRecStatus_6 });
            __lst_all.Add(new Option() { Key = "7", Title = Lang.txtRemittanceRecStatus_7 });
            __lst_all.Add(new Option() { Key = "8", Title = Lang.txtRemittanceRecStatus_8 });
            __lst_all.Add(new Option() { Key = "9", Title = Lang.txtRemittanceRecStatus_9 });
            __lst_all.Add(new Option() { Key = "10", Title = Lang.txtRemittanceRecStatus_10 });

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_all { get { return __lst_all; } }
    }
}
