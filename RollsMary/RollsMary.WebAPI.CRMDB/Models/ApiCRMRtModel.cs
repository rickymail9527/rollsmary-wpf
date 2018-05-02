using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.CRMDB.Models
{
    public class ApiCRMRtModel
    {
    }

    [DataContract]
    public class CRMDB_GetAgentInfoRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class SetProcessCustExternalRollRt : BaseRt
    {

        [DataMember]
        public List<SetProcessCustExternalRollModel> wLst { get; set; }


    }

    [DataContract]
    public class CRMDB_GetAgentRelatedAccountRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentTreeViewRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }


    [DataContract]
    public class CRMDB_GetAgentHSCheckInRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string Period { get; set; }
        [DataMember]
        public int NumberOfMonths { get; set; }
        [DataMember]
        public int? CompNo { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentHSRollingRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string Period { get; set; }
        [DataMember]
        public int NumberOfMonths { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentHSExpenseRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string Period { get; set; }
        [DataMember]
        public int NumberOfMonths { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentHSWinLossRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentHSCreditRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentInHouseSummaryRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public int LastCheckInTran { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentLastTranRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentCheckInByCageRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

    [DataContract]
    public class CRMDB_GetAgentFollowRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

}