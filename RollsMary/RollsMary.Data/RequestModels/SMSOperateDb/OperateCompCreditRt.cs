using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    public class OperateCompCreditRt : BaseListRt {

        [DataMember]
        public string wOperateCompCName { get; set; }

        /// <summary>
        /// 此參數是用於查詢 OperateCompCredit 用的
        /// </summary>
        [DataMember]
        public long wOperateCompCreditRID { get; set; }
    }
}