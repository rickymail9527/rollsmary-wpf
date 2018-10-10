using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_GetOperateTranFollowListRt : BaseListRt {

        [DataMember]
        public long? pFollowBy { get; set; }
        //[DataMember]
        //public System.DateTime pDate { get; set; }
        //[DataMember]
        //public int? pShift { get; set; }
        [DataMember]
        public string pType { get; set; }
    }
}
