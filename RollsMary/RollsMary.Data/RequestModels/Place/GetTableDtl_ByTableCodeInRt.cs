using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetTableDtl_ByTableCodeInRt : BaseListRt {

        [DataMember]
        public string pTableCodeIn { get; set; }
    }
}