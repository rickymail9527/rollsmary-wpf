using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TourTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TourTypeLst() {
            _lst.Add(new Option() { Key = "FOREIGN", Title = Lang.txtForeignTour });
            _lst.Add(new Option() { Key = "LOCAL", Title = Lang.txtLocalTour });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}