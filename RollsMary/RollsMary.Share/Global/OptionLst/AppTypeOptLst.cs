using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class AppTypeOptLst {
        //OP#41838, APP登入解鎖及IVR解鎖
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AppTypeOptLst() {
            __lst.Add(new Option() { Key = "MACAU", Title = Lang.txtMacauApp });
            __lst.Add(new Option() { Key = "INTERNATIONAL", Title = Lang.txtInternationalApp });
           
        }

        public static List<Option> Options { get { return __lst; } }

    }
}