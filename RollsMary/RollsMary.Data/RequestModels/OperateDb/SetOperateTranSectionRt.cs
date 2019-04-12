using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOperateTranSectionRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public long pOperateTranDtlRID { get; set; }

        [DataMember]
        public List<GetOperateTranCompLstResult> pOperateTranCompLst { get; set; }

        [DataMember]
        public string pOperateTranCompChgLst { get; set; }

        [DataMember]
        public int pCurrentSectionNo { get; set; }
        [DataMember]
        public decimal pCurrentSectionRolling { get; set; }

        [DataMember]
        public decimal pCurrentSectionWinLoss { get; set; }

        /// <summary>
        /// 原備註
        /// </summary>
        [DataMember]
        public string pCurrentSectionRemark { get; set; }

        [DataMember]
        public decimal pNextCapitalTemp { get; set; }

        /// <summary>
        /// 下一局出碼本金
        /// </summary>
        [DataMember]
        public decimal pNextOnTableCapitalAmt { get; set; }

        [DataMember]
        public string pNextCapitalTempRemark { get; set; }

        /// <summary>
        /// 新佔成備註
        /// </summary>
        [DataMember]
        public string pNextRemark { get; set; }

        /// <summary>
        /// 來貨人備註
        /// </summary>
        [DataMember]
        public string pIntroduceRemark { get; set; }

        [DataMember]
        public int pDefaultMainCompNo { get; set; }

        [DataMember]
        public char pSettleShift { get; set; }

        /// <summary>
        /// 新局槍手密碼
        /// </summary>
        [DataMember]
        public string pGunterPassword { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        /// <summary>
        /// 判斷是否場內,true:場內;false:場外;
        /// 場內:  wHavePlaceStaff = 1  &&  eOperateTrandtl.wIsMainIntroduce = 'Y'
        /// </summary>
        public bool pIsHavePlaceStaff { get; set; }

        /// <summary>
        /// 開工金額
        /// </summary>
        [DataMember]
        public string pOpenAmountStr { get; set; }
    }
}

