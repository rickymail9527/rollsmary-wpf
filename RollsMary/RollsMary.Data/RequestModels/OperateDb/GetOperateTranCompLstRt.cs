using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranCompLstRt : BaseListRt {
        [DataMember]
        public long pOperateTranRID { get; set; }

        [DataMember]
        public long pOperateTranDtlRID { get; set; }
        /// <summary>
        /// 局數
        /// </summary>
        [DataMember]
        public int pSectionNo { get; set; }
    }
}
