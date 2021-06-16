using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummary_IOUStatusDtl2Rt : BaseRt {
        /*	@pAgentCodeIn as varchar(18),
	@pCompNo as int,
	@pTranType as varchar(5),
	@pWithDownLv as varchar(1),
	@pIsExpire as varchar(1),
	@pShow2ndShareIOU as varchar(1),
	-- 查數易, 'Y' - if Search Agent is level 1, 'N' if Check Agent > level 1
	@pIsSHRMode as varchar(1) = 'N',
	@pIOUType as varchar(5), -- IOUType ='IOU' show IOU tran, ='CH' show cash, '' show both
	@pLocation as varchar(15) ='macau'*/

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pWithDownLv { get; set; }

        [DataMember]
        public string pIsExpire { get; set; }

        [DataMember]
        public string pShow2ndShareIOU { get; set; }

        [DataMember]
        public string pIsSHRMode { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }
    }
}