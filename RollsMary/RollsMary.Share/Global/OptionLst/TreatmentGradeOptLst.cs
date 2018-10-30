using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TreatmentGradeOptLst {
        private static List<Option> _lst = new List<Option>();

        static TreatmentGradeOptLst() {
            _lst.Add(new Option() { Key = "CLASS_1", Title = Lang.txtClass_1 });
            _lst.Add(new Option() { Key = "CLASS_2", Title = Lang.txtClass_2 });
            _lst.Add(new Option() { Key = "CLASS_3", Title = Lang.txtClass_3 });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
