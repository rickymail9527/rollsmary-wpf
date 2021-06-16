using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetExpTranByAgentCageRt : BaseRt {
        /*	@pAgentCodeIn			AS nvarchar(10) = '',
	@pCageCodeIn			AS nvarchar(10) = '',
	@pCardCodeIn			AS nvarchar(10) = '',
	@pExpGroup				AS nvarchar(10)='',		-- '' or 'UO'
	@pExpType				AS nvarchar(2)='',
	@pYearMth				AS varchar(6),
	@pLineGrp				AS varchar(10),
	@pExcludePrePayCard		AS NVARCHAR(1)='',--Y = 不包包括預付卡的消費
	@pLocationGrp			AS NVARCHAR(15)=''*/

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCardCodeIn { get; set; }

        [DataMember]
        public string pExpGroup { get; set; }

        [DataMember]
        public string pExpType { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pExcludePrePayCard { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}