using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Pit {

    public class RequestSourceTypeLst {
        private static List<Option> _lst = new List<Option>();

        static RequestSourceTypeLst() {
            _lst.Add(new Option() { Key = "", Title = Lang.txtAll });
            _lst.Add(new Option() { Key = "PITPAD", Title = Lang.txtPITPAD });
            _lst.Add(new Option() { Key = "QRCODE", Title = Lang.txtQRCODE });
        }

        public static List<Option> Options { get { return _lst; } }
       
    }
}