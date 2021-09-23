using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class RollSource {
        private static List<Option> _lst_IO = new List<Option>();
        private static List<Option> _lst_SO = new List<Option>();
        private static List<Option> _lst_CIO = new List<Option>();
        private static List<Option> _lst_Other = new List<Option>();
        private static List<Option> _lst_RollSource_Operate = new List<Option>();

        private static List<RollSourceModel> _lst_RollSource = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSourceV2 = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSource_Poker = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSource_Hold_Store = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSource_Hold_Comm = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSource_timely = new List<RollSourceModel>();
        //private static List<RollSourceModel> _lst_RollSource_Hold_IOU = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSource_All = new List<RollSourceModel>();
        private static List<RollSourceModel> _lst_RollSource_DICJ = new List<RollSourceModel>();
        private static List<Option> _lst_RollSource_IOUPenalty = new List<Option>();
        private static List<Option> _lst_RollSource_IOUPenalty_All = new List<Option>();


        static RollSource() {
            _lst_SO.Add(new Option() { Key = "CAPITAL", Title = Lang.txtCapitalTranS });
            _lst_SO.Add(new Option() { Key = "MTHINT", Title = Lang.wMthInterest });
            _lst_IO.Add(new Option() { Key = "IOU", Title = "" });
            _lst_CIO.Add(new Option() { Key = "CIOU", Title = "" });
            _lst_Other.Add(new Option() { Key = "", Title = "" });


            _lst_RollSource.Add(new RollSourceModel() { Key = "CAPITAL", Title = Lang.RollSourceType_CAPITAL, wTranType = "SO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "CAPITAL_M", Title = Lang.RollSourceType_CAPITAL_M, wTranType = "SO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "MTHINT", Title = Lang.RollSourceType_MTHINT, wTranType = "SO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "MTHINT_M", Title = Lang.RollSourceType_MTHINT_M, wTranType = "SO" });

            if (!SysInfo.IsTelB) {
                _lst_RollSource.Add(new RollSourceModel() { Key = "MASTER", Title = Lang.RollSourceType_MASTER, wTranType = "SO" });
            }

            _lst_RollSource.Add(new RollSourceModel() { Key = "CREDIT", Title = Lang.RollSourceType_CREDIT, wTranType = "SO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "CIO", Title = Lang.RollSourceType_CIO, wTranType = "CIO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "IOU", Title = Lang.RollSourceType_IOU, wTranType = "IO" });

            _lst_RollSourceV2.AddRange(_lst_RollSource);
            _lst_RollSource_Poker.AddRange(_lst_RollSource);

            if (!SysInfo.IsTelB) {
                _lst_RollSource_Poker.Add(new RollSourceModel() { Key = "POKER", Title = Lang.RollSourceType_POKER, wTranType = "PO" });
            }

            _lst_RollSource.Add(new RollSourceModel() { Key = "HOLD_STORE", Title = Lang.RollSourceType_HOLD_STORE, wTranType = "SO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "HOLD_COMM", Title = Lang.RollSourceType_HOLD_COMM, wTranType = "SO" });
            _lst_RollSource.Add(new RollSourceModel() { Key = "TIMELY", Title = Lang.RollSourceType_TIMELY, wTranType = "SO" });

            _lst_RollSource_Hold_Store.Add(new RollSourceModel() { Key = "HOLD_STORE", Title = Lang.RollSourceType_HOLD_STORE, wTranType = "SO" });
            _lst_RollSource_Hold_Comm.Add(new RollSourceModel() { Key = "HOLD_COMM", Title = Lang.RollSourceType_HOLD_COMM, wTranType = "SO" });
            _lst_RollSource_timely.Add(new RollSourceModel() { Key = "TIMELY", Title = Lang.RollSourceType_TIMELY, wTranType = "SO" });
            //_lst_RollSource_Hold_IOU.Add(new RollSourceModel() { Key = "HOLD_MAXIOU", Title = Lang.typeMarkerActionType_HOLDMAXIOU, wTranType = "CIO" });



            _lst_RollSource_All.Add(new RollSourceModel() { Key = "", Title = "", wTranType = "" });
            _lst_RollSource_All.AddRange(_lst_RollSource);

            if (!SysInfo.IsTelB) {
                _lst_RollSource_All.Add(new RollSourceModel() { Key = "POKER", Title = Lang.RollSourceType_POKER, wTranType = "PO" });
            }

            //_lst_RollSource_All.AddRange(_lst_RollSource_Hold_Store);
            //_lst_RollSource_All.AddRange(_lst_RollSource_Hold_Comm);
            //_lst_RollSource_All.AddRange(_lst_RollSource_Hold_IOU);

            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "CAPITAL", Title = Lang.RollSourceType_CAPITAL });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "CAPITAL_M", Title = Lang.RollSourceType_CAPITAL_M });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "MTHINT", Title = Lang.RollSourceType_MTHINT });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "MTHINT_M", Title = Lang.RollSourceType_MTHINT_M });
            if (!SysInfo.IsTelB) {
                _lst_RollSource_IOUPenalty.Add(new Option() { Key = "MASTER", Title = Lang.RollSourceType_MASTER });
            }
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "CREDIT", Title = Lang.RollSourceType_CREDIT });

            if (!SysInfo.IsTelB) {
                _lst_RollSource_IOUPenalty.Add(new Option() { Key = "POKER", Title = Lang.RollSourceType_POKER });
            }
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "CIO", Title = Lang.RollSourceType_CIO });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "IOU", Title = Lang.RollSourceType_IOU });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "HOLD_STORE", Title = Lang.RollSourceType_HOLD_STORE });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "HOLD_COMM", Title = Lang.RollSourceType_HOLD_COMM });
            _lst_RollSource_IOUPenalty.Add(new Option() { Key = "TIMELY", Title = Lang.RollSourceType_TIMELY });

            _lst_RollSource_IOUPenalty_All.Add(new Option() { Key = "", Title = Lang.All });
            _lst_RollSource_IOUPenalty_All.AddRange(_lst_RollSource_IOUPenalty);


            _lst_RollSource_Operate.Add(new Option() { Key = "CIO", Title = Lang.RollSourceType_CIO });
            _lst_RollSource_Operate.Add(new Option() { Key = "IOU", Title = "IOU" });
            _lst_RollSource_Operate.Add(new Option() { Key = "CAPITAL", Title = Lang.RollSourceType_CAPITAL });


            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "CAPITAL", Title = Lang.RollSourceType_CAPITAL, wTranType = "SO" });
            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "CAPITAL_M", Title = Lang.RollSourceType_CAPITAL_M, wTranType = "SO" });
            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "CREDIT", Title = Lang.RollSourceType_CREDIT, wTranType = "SO" });
            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "CIO", Title = Lang.RollSourceType_CIO, wTranType = "CIO" });
            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "IOU", Title = Lang.RollSourceType_IOU, wTranType = "IO" });

            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "HOLD_STORE", Title = Lang.RollSourceType_HOLD_STORE, wTranType = "SO" });
            _lst_RollSource_DICJ.Add(new RollSourceModel() { Key = "HOLD_COMM", Title = Lang.RollSourceType_HOLD_COMM, wTranType = "SO" });

        }

        public static List<Option> Options_IO {
            get {
                return _lst_IO;
            }
        }
        public static List<Option> Options_SO {
            get {
                return _lst_SO;
            }
        }
        public static List<Option> Options_CIO {
            get {
                return _lst_CIO;
            }
        }
        public static List<Option> Options_Other {
            get {
                return _lst_Other;
            }
        }

        public static List<RollSourceModel> Options_RollSource {
            get {
                return _lst_RollSource;
            }
        }
        public static List<RollSourceModel> Options_RollSourceV2 {
            get {
                return _lst_RollSourceV2;
            }
        }

        public static List<RollSourceModel> Options_RollSource_Poker {
            get {
                return _lst_RollSource_Poker;
            }
        }
        public static List<RollSourceModel> Options_RollSource_Hold_Store {
            get {
                return _lst_RollSource_Hold_Store;
            }
        }
        public static List<RollSourceModel> Options_RollSource_Hold_Comm {
            get {
                return _lst_RollSource_Hold_Comm;
            }
        }
        public static List<RollSourceModel> Options_RollSource_Timely {
            get {
                return _lst_RollSource_timely;
            }
        }
        //public static List<RollSourceModel> Options_RollSource_Hold_IOU {
        //    get {
        //        return _lst_RollSource_Hold_IOU;
        //    }
        //}
        public static List<RollSourceModel> Options_RollSource_All {
            get {
                return _lst_RollSource_All;
            }
        }

        public static List<RollSourceModel> Options_RollSource_DICJ {
            get {
                return _lst_RollSource_DICJ;
            }
        }

        public static List<Option> Options_RollSource_IOUPenalty {
            get {
                return _lst_RollSource_IOUPenalty;
            }
        }

        public static List<Option> Options_RollSource_IOUPenalty_All {
            get {
                return _lst_RollSource_IOUPenalty_All;
            }
        }


        public static List<Option> Options_RollSource_Operate_All {
            get {
                return _lst_RollSource_Operate;
            }
        }
    }
}
