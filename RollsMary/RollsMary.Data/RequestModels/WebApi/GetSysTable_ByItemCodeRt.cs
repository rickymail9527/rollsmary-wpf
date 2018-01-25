using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetSysTable_ByItemCodeRt : BaseListRt {

        [DataMember]
        public string pItemCode { get; set; }
    }
}