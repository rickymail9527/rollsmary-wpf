using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Remittance {
    public class RecStatusExchangeOptLst {

        private static List<Option> __lst = new List<Option>();
        static RecStatusExchangeOptLst() {

            __lst.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lst.Add(new Option() { Key = "A", Title = Lang.txtBPlayExchangeStatusNone });
            __lst.Add( new Option() { Key = "T", Title = Lang.txtBPlayExchangeStatusSuccess });            

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
