using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class OperateCompRt : BaseListRt {

        [DataMember]
        public string wIsSystem { get; set; }

        [DataMember]
        public string wCompCName { get; set; }

        [DataMember]
        public string wStatus { get; set; }

        /// <summary>
        /// 此參數是用於查詢 OperateCompDtl 用的
        /// </summary>
        [DataMember]
        public long wOperateCompRID { get; set; }

        /// <summary>
        /// 根据RowID获取实体
        /// </summary>
        [DataMember]
        public long pHCompRowID { get; set; }

        /// <summary>
        /// 根据RowID获取实体
        /// </summary>
        [DataMember]
        public long pHCompDtlRowID { get; set; }
    }
}