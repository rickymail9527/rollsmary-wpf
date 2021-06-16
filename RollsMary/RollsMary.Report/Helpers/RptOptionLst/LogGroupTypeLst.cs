using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Report.Helpers.RptOptionLst {
    class LogGroupTypeLst : OptionLstBase {
        public LogGroupTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll }); //全部
                Options.Add(new Option() { Key = "OVERDUE_MARKER_SET", Title = Lang.txtRptByOverdueMarkerSet });  //下線過期出碼通知
                Options.Add(new Option() { Key = "COND_SET", Title = Lang.txtRptByCondSet });    //下線戶口條件設定
                Options.Add(new Option() { Key = "BPLAY_RATIO_SET", Title = Lang.txtRptByBPlayRatio });  //B仔佔成
                Options.Add(new Option() { Key = "HOLD_CHIPTRAN", Title = Lang.txtRptByHoldChipTran });  //凍結下線存款
                Options.Add(new Option() { Key = "SET_ENABLE_APPS_SETTING", Title = Lang.txtRptBySetEnableAppsSetting });  //股東下線設定權限



            }
        }
    }
}
