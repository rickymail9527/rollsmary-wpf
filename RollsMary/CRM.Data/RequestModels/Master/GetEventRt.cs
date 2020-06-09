using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetEventRt : BaseRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

    }
}
