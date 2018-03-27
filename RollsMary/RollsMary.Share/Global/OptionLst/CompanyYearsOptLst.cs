using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class CompanyYearsOptLst {
        private static List<Option> _lst = new List<Option>();

        static CompanyYearsOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "EMAIL", Title = "2" + Lang.year + Lang.txtBelow });
            _lst.Add(new Option() { Key = "EMAIL", Title = "2" + Lang.year + "- 5" + Lang.year });
            _lst.Add(new Option() { Key = "EMAIL", Title = "6" + Lang.year + "- 10" + Lang.year });
            _lst.Add(new Option() { Key = "EMAIL", Title = "11" + Lang.year + "- 15" + Lang.year });
            _lst.Add(new Option() { Key = "EMAIL", Title = "16" + Lang.year + "- 20" + Lang.year });
            _lst.Add(new Option() { Key = "EMAIL", Title = "20" + Lang.year + "- 50" + Lang.year });
            _lst.Add(new Option() { Key = "EMAIL", Title = "50" + Lang.year + Lang.txtAbove });





        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}





