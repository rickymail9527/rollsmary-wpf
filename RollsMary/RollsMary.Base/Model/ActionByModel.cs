using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.ComponentModel;

namespace RollsMary.Base.Model {

    public class ActionByModel : ModelBase {
        /// <summary>
        /// Case for apps/ipad
        /// </summary>
        public long pUpdBy { get; set; }

        /// <summary>
        /// 是否檢查自訂密碼
        /// </summary>
        public bool IsCheckActionCode2nd { get; set; }

        /// <summary>
        /// 返回時第一個密碼
        /// </summary>
        [DefaultValue("")]
        public string ActionCode1st { get; set; }

        /// <summary>
        /// 返回時第二個密碼
        /// </summary>
        [DefaultValue("")]
        public string ActionCode2nd { get; set; }

        /// <summary>
        /// 員工卡密碼
        /// </summary>
        [DefaultValue("")]
        public string CardActionCode { get; set; }

        /// <summary>
        /// 返回時檢查用FunctionCd
        /// </summary>
        public string FunctionCd { get; set; }

        /// <summary>
        /// 返回時檢查用ActionType
        /// </summary>
        public string ActionType { get; set; }

        /// <summary>
        /// 返回時檢查用 是否特殊按鈕
        /// </summary>
        [DefaultValue(false)]
        public bool RtnSpecial { get; set; }

        /// <summary>
        /// 返回時檢查用 CommandLst
        /// </summary>
        public CommandLst Command { get; set; }

        /// <summary>
        /// Action By Page 時是否檢查受權人
        /// IVR Page 時是否之後需要檢查受權人
        /// </summary>
        [DefaultValue(false)]
        public bool pCheckAuth { get; set; }

        /// <summary>
        /// 檢查項目
        /// </summary>
        public Action_CheckingType CheckType { get; set; }

        public IVRType IVRType { get; set; }

        /// <summary>
        /// 傳入時為代理 || 還回時為檢查IVR 的戶口
        /// </summary>
        public string pAgentCodeIn { get; set; }

        public string pUpLvlAgentCodeIn { get; set; }

        public string pType { get; set; }

        /// <summary>
        /// 是否已跳過IVR
        /// </summary>
        [DefaultValue(false)]
        public IVRStatus pIVRStatus { get; set; }

        public string pToken { get; set; }

        public long pAuthID { get; set; }

        public string pIVRpw { get; set; }

        public bool pIsAsync { get; set; }


        [DefaultValue(false)]
        public bool pIsStoreOutCheck { get; set; }

        [DefaultValue(false)]
        public bool pIsV2 { get; set; }

        public long? pByPassUserRid { get; set; }

        /// <summary>
        /// 行動語音認證的時候需要傳Lang給IVR
        /// </summary>
        [DefaultValue("")]
        public string pIVRLang { get; set; }
    }
}