using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class EmployStatusOptLst {
        private static List<Option> _lst = new List<Option>();

        static EmployStatusOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "SELF", Title = Lang.txtSelfEmployed });
            _lst.Add(new Option() { Key = "FULL", Title = Lang.txtFullTime });
            _lst.Add(new Option() { Key = "PART", Title = Lang.txtPartTime });
            _lst.Add(new Option() { Key = "UNEMPLOY", Title = Lang.txtUnemployed });


        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}



