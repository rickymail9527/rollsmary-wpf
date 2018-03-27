using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class CustCharOptLst {
        private static List<Option> _lst = new List<Option>();

        static CustCharOptLst() {

            _lst.Add(new Option() { Key = "A", Title = Lang.txtInformal });
            _lst.Add(new Option() { Key = "B", Title = Lang.txtGenerous });
            _lst.Add(new Option() { Key = "C", Title = Lang.txtCourteous });
            _lst.Add(new Option() { Key = "D", Title = Lang.txtHumorous });
            _lst.Add(new Option() { Key = "E", Title = Lang.txtBold });
            _lst.Add(new Option() { Key = "F", Title = Lang.txtElegant });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtConfidence });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtGreatIdea });
            _lst.Add(new Option() { Key = "G", Title = Lang.TxtTimid });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtStingy });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtWinning });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtAnxious });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtMean });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtFuss });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtIrritable });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtSilent });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}

