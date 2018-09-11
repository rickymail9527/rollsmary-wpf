using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetTravelPackageList_ShareRt : BaseListRt {

        [DataMember]
        public char pStatus { get; set; }
    }
}