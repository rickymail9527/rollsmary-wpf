using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Master {
      [DataContract]
    public class GetEventCodeRt : BaseListRt
    {
        [DataMember]
        public string pwLangcd { get; set; }

        [DataMember]
        public char pwStatus { get; set; }
        
    }
}
