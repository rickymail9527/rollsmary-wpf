using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Operate {

    [DataContract]
    public class GetOperateTranCompRt : BaseListRt {

        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}