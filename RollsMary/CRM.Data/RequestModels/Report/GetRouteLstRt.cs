using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetRouteLstRt : BaseRt {
        [DataMember]
        public string pVehicle { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }

}
