using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Marker {

    public class MarkerActionTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _porkerLst = new List<Option>();
        private static List<Option> _porkerProsLst = new List<Option>();
        private static List<Option> _lst_DICJ = new List<Option>();

        static MarkerActionTypeLst() {

            _lst_DICJ.Add(new Option() { Key = "IOU", Title = Lang.typeMarkerActionType_IOU });

            _lst.Add(new Option() { Key = "IOU", Title = Lang.typeMarkerActionType_IOU });
            _lst.Add(new Option() { Key = "HOLD_STORE", Title = Lang.typeMarkerActionType_HOLDSTORE });
            _lst.Add(new Option() { Key = "HOLD_COMM", Title = Lang.typeMarkerActionType_HOLDCOMM });
            _lst.Add(new Option() { Key = "HOLD_MAXIOU", Title = Lang.typeMarkerActionType_HOLDMAXIOU });
            _lst.Add(new Option() { Key = "TIMELY", Title = Lang.typeMarkerActionType_TIMELY });


            if (!SysInfo.IsTelB) {
                _lst.Add(new Option() { Key = "POKER", Title = Lang.typeMarkerActionType_POKER });
                _lst.Add(new Option() { Key = "POKERPROS", Title = Lang.typeMarkerActionType_POKERPROS });
            }

            _porkerLst.Add(new Option() { Key = "POKER", Title = Lang.typeMarkerActionType_POKER });
            _porkerProsLst.Add(new Option() { Key = "POKERPROS", Title = Lang.typeMarkerActionType_POKERPROS });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> PokerOptions {
            get {
                return _porkerLst;
            }
        }

        public static List<Option> PokerProsOptions {
            get {
                return _porkerProsLst;
            }
        }
        public static List<Option> Options_DICJ {
            get {
                return _lst_DICJ;
            }
        }
    }
}
