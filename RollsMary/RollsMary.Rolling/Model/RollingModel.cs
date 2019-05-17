using RollsMary.Share.Models;

namespace RollsMary.Rolling.Model {

    public class RollingModel : ModelBase {

        public string wBPlayRefNo { get; set; }

        public long wCustomerRID { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public string wChipCode { get; set; }

        public string wPlayType { get; set; }

        public string wCapitalType { get; set; }

        public string wIOURefNo { get; set; }

        public int wCompNo { get; set; }

        public long wTelebetRid { get; set; }

        public string wTelbSessionID { get; set; }

        public string wTelbType { get; set; }

        public string wTelbCustomerID { get; set; }

        public string wIsSecretPlay { get; set; }

        public string wTelbCashType { get; set; }

        public string wType { get; set; }

        public string wExtNo { get; set; }

        public string wGameOpUserId { get; set; }

        public string wCreditType { get; set; }

        public string wTranType { get; set; }

        public long? wTelebetSessionID { get; set; }

        public long? wCustExternalRollRowID { get; set; }

        public long? wCustExternalRollDtlRowID { get; set; }

        public long? wPropsChipRowID { get; set; }

        public string wCardCode { get; set; }

        //2019-02-19 OP#25666 Feature [SCM] 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wEPlayType
        //要Call阿fung的API， 傳過去
        public string wEPlayType { get; set; }
    }
}


