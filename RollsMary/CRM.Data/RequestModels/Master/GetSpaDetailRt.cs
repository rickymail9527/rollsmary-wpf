using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetSpaDetailRt:BaseListRt
    {
        [DataMember]
        public string pwLangcd { get; set; }

        [DataMember]
        public string pwStatus { get; set; }
        
    }
}
