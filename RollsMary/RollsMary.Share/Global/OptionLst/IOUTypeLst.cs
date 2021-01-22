using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUTypeLst {
        private static List<Option> _lst = new List<Option>();

        static IOUTypeLst() {
            _lst.Add(new Option() { Key = "IOU", Title = Lang.typeChipRtnType_IOU });
            _lst.Add(new Option() { Key = "CH", Title = Lang.typeChipRtnType_CH });
            _lst.Add(new Option() { Key = "FIOU", Title = Lang.typeChipRtnType_F });
            _lst.Add(new Option() { Key = "YIOU", Title = Lang.typeChipRtnType_Y });
            _lst.Add(new Option() { Key = "FM", Title = Lang.txtCapitalTranF });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}