using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerReserveStageOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerReserveStageOptLst() {


            __lst.Add(new Option() { Key = "INVITE", Title = Lang.txtPokerReserveRecStage_Invite });
            __lst.Add(new Option() { Key = "CANCEL", Title = Lang.txtPokerReserveRecStage_Reject });
            __lst.Add(new Option() { Key = "WAITING", Title = Lang.txtPokerReserveRecStage_Waiting });
            __lst.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerReserveRecStage_Pending });
            __lst.Add(new Option() { Key = "CONFIRM", Title = Lang.txtPokerReserveRecStage_Confirm });



            __lstall.Add(new Option() { Key = "", Title = Lang.All });
            __lstall.Add(new Option() { Key = "INVITE", Title = Lang.txtPokerReserveRecStage_Invite });
            __lstall.Add(new Option() { Key = "CANCEL", Title = Lang.txtPokerReserveRecStage_Reject });
            __lstall.Add(new Option() { Key = "WAITING", Title = Lang.txtPokerReserveRecStage_Waiting });
            __lstall.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerReserveRecStage_Pending });
            __lstall.Add(new Option() { Key = "CONFIRM", Title = Lang.txtPokerReserveRecStage_Confirm });



        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_all { get { return __lstall; } }
    }
}
