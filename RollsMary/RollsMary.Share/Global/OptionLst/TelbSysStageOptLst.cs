using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbSysStageOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();
        private static List<Option> __lstAllV2 = new List<Option>();
        private static List<Option> __lstEasyBet = new List<Option>();
        private static List<Option> __lstAllV3 = new List<Option>();
        private static List<Option> __lstAllV3_V2 = new List<Option>();

        static TelbSysStageOptLst() {


            /*
            eTelebetTran - wSysStage
            v1
            1 = 買碼要求未確認
            2 = Rollsmary 買確要求已確認
            3 = Call SCM 快速存入
            4 = Rollsmary 買碼成功
            5 = Call SCM 買碼成功
            8 = 客人離場

            v2
            1 = 資金存入未確認
            3 = Call SCM FundIn
            8 = 客人離場
            9 = 交易成功'
            */

            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "1", Title = Lang.txtTelbSysStageOptLst_v1_1 });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtTelbSysStageOptLst_v1_2 });
            __lst.Add(new Option() { Key = "3", Title = Lang.txtTelbSysStageOptLst_v1_3 });
            __lst.Add(new Option() { Key = "4", Title = Lang.txtTelbSysStageOptLst_v1_4 });
            __lst.Add(new Option() { Key = "5", Title = Lang.txtTelbSysStageOptLst_v1_5 });
            __lst.Add(new Option() { Key = "8", Title = Lang.txtTelbSysStageOptLst_v1_8 });

            __lstEasyBet.Add(new Option() { Key = "", Title = Lang.All });
            __lstEasyBet.Add(new Option() { Key = "201", Title = Lang.txtTelbSysStageOptLst_v2_1 });
            __lstEasyBet.Add(new Option() { Key = "202", Title = Lang.txtTelbSysStageOptLst_v2_2 });
            __lstEasyBet.Add(new Option() { Key = "203", Title = Lang.txtTelbSysStageOptLst_v2_3 });
            //__lstV2.Add(new Option() { Key = "204", Title = Lang.txtTelbSysStageOptLst_v2_4 });
            __lstEasyBet.Add(new Option() { Key = "208", Title = Lang.txtTelbSysStageOptLst_v2_8 });
            __lstEasyBet.Add(new Option() { Key = "209", Title = Lang.txtTelbSysStageOptLst_v2_9 });

            __lstV2.Add(new Option() { Key = "", Title = Lang.All });
            __lstV2.Add(new Option() { Key = "1", Title = Lang.txtTelbSysStageOptLst_v2_2 });
            __lstV2.Add(new Option() { Key = "3", Title = Lang.txtTelbSysStageOptLst_v2_3 });
            __lstV2.Add(new Option() { Key = "8", Title = Lang.txtTelbSysStageOptLst_v2_8 });
            __lstV2.Add(new Option() { Key = "9", Title = Lang.txtTelbSysStageOptLst_v2_9 });

            __lstAllV2.Add(new Option() { Key = "", Title = Lang.All });
            __lstAllV2.Add(new Option() { Key = "1", Title = Lang.txtTelbSysStageOptLst_v2_2 });
            __lstAllV2.Add(new Option() { Key = "3", Title = Lang.txtTelbSysStageOptLst_v2_3 });
            __lstAllV2.Add(new Option() { Key = "8", Title = Lang.txtTelbSysStageOptLst_v2_8 });
            __lstAllV2.Add(new Option() { Key = "9", Title = Lang.txtTelbSysStageOptLst_v2_9 });
            __lstAllV2.Add(new Option() { Key = "201", Title = Lang.txtTelbSysStageOptLst_v2_1 });
            __lstAllV2.Add(new Option() { Key = "202", Title = Lang.txtTelbSysStageOptLst_v2_2 });
            __lstAllV2.Add(new Option() { Key = "203", Title = Lang.txtTelbSysStageOptLst_v2_3 });
            __lstAllV2.Add(new Option() { Key = "208", Title = Lang.txtTelbSysStageOptLst_v2_8 });
            __lstAllV2.Add(new Option() { Key = "209", Title = Lang.txtTelbSysStageOptLst_v2_9 });

            __lstAllV3.Add(new Option() { Key = "", Title = Lang.All });
            __lstAllV3.Add(new Option() { Key = "301", Title = Lang.txtTelbSysStageOptLst_v3_1 });
            __lstAllV3.Add(new Option() { Key = "302", Title = Lang.txtTelbSysStageOptLst_v3_2 });
            __lstAllV3.Add(new Option() { Key = "303", Title = Lang.txtTelbSysStageOptLst_v3_3 });
            __lstAllV3.Add(new Option() { Key = "308", Title = Lang.txtTelbSysStageOptLst_v3_8 });
            __lstAllV3.Add(new Option() { Key = "309", Title = Lang.txtTelbSysStageOptLst_v3_9 });

            __lstAllV3_V2.Add(new Option() { Key = "", Title = Lang.All });
            __lstAllV3_V2.Add(new Option() { Key = "303", Title = Lang.txtTelbSysStageOptLst_v3_3 });
            __lstAllV3_V2.Add(new Option() { Key = "308", Title = Lang.txtTelbSysStageOptLst_v3_8 });
            __lstAllV3_V2.Add(new Option() { Key = "309", Title = Lang.txtTelbSysStageOptLst_v3_9 });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_EasyBet { get { return __lstEasyBet; } }

        public static List<Option> Options_V2 { get { return __lstV2; } }

        public static List<Option> Options_AllV2 { get { return __lstAllV2; } }

        public static List<Option> Options_AllV3 { get { return __lstAllV3; } }

        public static List<Option> Options_AllV3_V2 { get { return __lstAllV3_V2; } }
    }
}