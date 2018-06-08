using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.EMI.Models
{
    public class ApiEMIRtModels
    {
    }

    [DataContract]
    public class EMI_GetAvailableBalRt
    {
        [DataMember]
        public string pCardNo { get; set; }
    }


    [DataContract]
    public class EMI_SetUsrChipTranWithdrawRt : BaseRt
    {
        [DataMember]
        public string pCardNo { get; set; }
        [DataMember]
        public decimal pAmount { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pTxToken { get; set; }
        [DataMember]
        public string pCompany { get; set; }
        [DataMember]
        public string pShop { get; set; }
    }

    [DataContract]
    public class EMI_SetUsrChipRollBackRt : BaseRt
    {
        [DataMember]
        public string pTxToken { get; set; }
    }

}