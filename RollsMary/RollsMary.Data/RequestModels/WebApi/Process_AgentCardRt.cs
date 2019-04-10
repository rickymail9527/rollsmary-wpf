using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class Process_AgentCardRt : BaseRt {

        [DataMember]
        public string pTxId { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCardNo { get; set; }

        [DataMember]
        public string pShopName { get; set; }

        [DataMember]
        public string pInternalTx { get; set; }

        [DataMember]
        public string pCardType { get; set; }

        [DataMember]
        public DateTime? pTxTime { get; set; }

        [DataMember]
        public string pTxYear { get; set; }

        [DataMember]
        public string pTxMonth { get; set; }

        [DataMember]
        public decimal? pTotalPrice { get; set; }

        [DataMember]
        public string pCompsumptionType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pExpCategory { get; set; }

        [DataMember]
        public string pCustName { get; set; }

        [DataMember]
        public string pAuthorizer_CRM { get; set; }

        [DataMember]
        public string pProductCategory { get; set; }

        [DataMember]
        public string pProductDetail { get; set; }
    }

    [DataContract]
    public class ApiUOResult {

        [DataMember]
        public string wResponseCode { get; set; }

        [DataMember]
        public string wErrorCode { get; set; }

        [DataMember]
        public string wMessage { get; set; }

        [DataMember]
        public decimal? wStoreChip { get; set; }

        [DataMember]
        public decimal? wStoreCashChip { get; set; }

        [DataMember]
        public string wTxID { get; set; }

        [DataMember]
        public decimal? wCommAmt { get; set; }

        [DataMember]
        public List<ApiUOAgentDrinkLst> DrinkCollect { get; set; }
    }

    [DataContract]
    public class ApiUOAgentDrinkLst {

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wYear { get; set; }

        [DataMember]
        public string wMonth { get; set; }

        [DataMember]
        public decimal wDrinkAmt { get; set; }

        [DataMember]
        public decimal wExpAmt { get; set; }

        [DataMember]
        public decimal wCommAmt { get; set; }

        [DataMember]
        public decimal wExpenseC { get; set; }
    }
}