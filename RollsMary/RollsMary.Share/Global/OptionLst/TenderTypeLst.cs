using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TenderTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TenderTypeLst() {
            _lst.Add(new Option() { Key = "Cash", Title = "現金" });
            _lst.Add(new Option() { Key = "F.Chips", Title = "外館碼" });
            _lst.Add(new Option() { Key = "Chq", Title = "支票" });
            _lst.Add(new Option() { Key = "CO", Title = "本票" });
            _lst.Add(new Option() { Key = "TT in", Title = "匯入電匯" });
            _lst.Add(new Option() { Key = "TT in Chq", Title = "匯入支票" });
            _lst.Add(new Option() { Key = "TT in CO", Title = "匯入本票" });
            _lst.Add(new Option() { Key = "TT out", Title = "匯出電匯" });
            _lst.Add(new Option() { Key = "NNC", Title = "泥碼" });
            _lst.Add(new Option() { Key = "Chips", Title = "現金碼" });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}