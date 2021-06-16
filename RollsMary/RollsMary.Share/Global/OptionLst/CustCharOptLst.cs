using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class CustCharOptLst {
        private static List<Option> _lst = new List<Option>();

        static CustCharOptLst() {

            _lst.Add(new Option() { Key = "Informal", Title = Lang.txtInformal });
            _lst.Add(new Option() { Key = "Generous", Title = Lang.txtGenerous });
            _lst.Add(new Option() { Key = "Courteous", Title = Lang.txtCourteous });
            _lst.Add(new Option() { Key = "Humorous", Title = Lang.txtHumorous });
            _lst.Add(new Option() { Key = "Bold", Title = Lang.txtBold });
            _lst.Add(new Option() { Key = "Elegant", Title = Lang.txtElegant });
            _lst.Add(new Option() { Key = "Confidence", Title = Lang.txtConfidence });
            _lst.Add(new Option() { Key = "GreatIdea", Title = Lang.txtGreatIdea });
            _lst.Add(new Option() { Key = "Timid", Title = Lang.TxtTimid });
            _lst.Add(new Option() { Key = "Stingy", Title = Lang.txtStingy });
            _lst.Add(new Option() { Key = "Winning", Title = Lang.txtWinning });
            _lst.Add(new Option() { Key = "Anxious", Title = Lang.txtAnxious });
            _lst.Add(new Option() { Key = "Mean", Title = Lang.txtMean });
            _lst.Add(new Option() { Key = "Fuss", Title = Lang.txtFuss });
            _lst.Add(new Option() { Key = "Irritable", Title = Lang.txtIrritable });
            _lst.Add(new Option() { Key = "Silent", Title = Lang.txtSilent });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}

