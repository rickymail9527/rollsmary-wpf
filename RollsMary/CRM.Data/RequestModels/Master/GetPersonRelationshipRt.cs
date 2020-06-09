using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonRelationshipRt : BaseRt {
        [DataMember]
        public long pPersonId { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
