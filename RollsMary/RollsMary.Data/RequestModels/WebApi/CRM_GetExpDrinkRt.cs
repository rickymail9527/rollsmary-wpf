using System.Runtime.Serialization;
// AccountOverview2015
// AccountPointBal2015
// Account&Contact2015
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRM_GetExpDrinkRt {
        [DataMember]
        public string AgentId { get; set; }
        [DataMember]
        public string YearMth { get; set; }
        [DataMember]
        public string Location { get; set; }

        public CRM_GetExpDrinkRt() {
            this.YearMth = "";
            this.Location = "macau";
        }
    }

}
