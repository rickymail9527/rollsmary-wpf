using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetServiceCounterContactRt : BaseRt {
        [DataMember]
        public long pSeriverCounterRID { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

    }

}
