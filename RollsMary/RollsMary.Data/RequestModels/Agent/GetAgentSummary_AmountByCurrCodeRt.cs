using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummary_AmountByCurrCodeRt : BaseRt {
        /*	@pAgentCodeIn AS VARCHAR(20)
	,@pYear AS VARCHAR(4)
	,@pMonth AS VARCHAR(2)
	,@pCardCodeIn AS NVARCHAR(10)
	,@pShowCommDrink AS VARCHAR(1) = 'N'
	,@pLocation AS NVARCHAR(15) = 'MACAU'
	,@pCompNo AS INT*/

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public string pCardCodeIn { get; set; }

        [DataMember]
        public string pShowCommDrink { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public char pWithHiddenPlay { get; set; }

        //[DataMember]
        //public List<FilterModel> pFilter { get; set; }

        [DataMember]
        public XElement pFilter { get; set; }

    }
}