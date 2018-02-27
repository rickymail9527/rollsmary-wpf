using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetMthEndPeriodRt : BaseRt {

        [DataMember]
        public string pLineGrp { get; set; }
    }
}