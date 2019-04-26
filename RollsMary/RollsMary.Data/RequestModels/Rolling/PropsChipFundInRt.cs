using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class PropsChipFundInRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long pRollTranRid { get; set; }

        [DataMember]
        public long pFundInTranRid { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public decimal pAmount { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }

        [DataMember]
        public string pIsEnableSCMv3 { get; set; }

        /// <summary>
        /// 2019-02-19 OP#25666 Feature [SCM] 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲。
        /// 傳給阿fung那邊的API（/api/v3/admin/propZoneWallet/fundIn  & /api/V2/Rollex/PreFundInForZone）
        /// </summary>
        [DataMember]
        public string pEPlayType { get; set; }

    }
}
