using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentMarkerGradeOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentMarkerGradeOptLst() {
            _lst.Add(new Option() { Key = "1", Title = Lang.txtMarkerGrade1 });
            _lst.Add(new Option() { Key = "2", Title = Lang.txtMarkerGrade2 });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}

