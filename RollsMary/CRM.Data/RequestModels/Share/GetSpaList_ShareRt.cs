using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSpaList_ShareRt : BaseListRt {

        [DataMember]
        public string pStatus { get; set; }
    }
}
