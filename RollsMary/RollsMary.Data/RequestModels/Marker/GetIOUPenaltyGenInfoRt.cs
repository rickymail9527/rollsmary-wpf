using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUPenaltyGenInfoRt : BaseRt {
        /*
         * 	@pYearMth varchar(6),
	@pLineGrp nvarchar(2) = '',
	@pMType nvarchar(10)
         */

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pMType { get; set; }
    }
}