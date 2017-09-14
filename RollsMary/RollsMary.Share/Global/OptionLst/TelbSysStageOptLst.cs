using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbSysStageOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();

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

            __lstV2.Add(new Option() { Key = "", Title = Lang.All });
            __lstV2.Add(new Option() { Key = "1", Title = Lang.txtTelbSysStageOptLst_v2_1 });
            __lstV2.Add(new Option() { Key = "3", Title = Lang.txtTelbSysStageOptLst_v2_3 });
            __lstV2.Add(new Option() { Key = "8", Title = Lang.txtTelbSysStageOptLst_v2_8 });
            __lstV2.Add(new Option() { Key = "9", Title = Lang.txtTelbSysStageOptLst_v2_9 });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_V2 { get { return __lstV2; } }
    }
}