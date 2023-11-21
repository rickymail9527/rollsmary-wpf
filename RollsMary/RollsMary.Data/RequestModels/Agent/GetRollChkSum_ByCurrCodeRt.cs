using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetRollChkSum_ByCurrCodeRt : BaseListRt {
        /*	@pAgentCodeIn	AS	varchar(20),
	@pYear		AS  NVARCHAR(4),
	@pMonth		AS  nvarchar(2),
	@pLocation AS NVARCHAR(15),
	@pCurrCode  as char(3)*/

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public char pWithHiddenPlay { get; set; }
    }
}