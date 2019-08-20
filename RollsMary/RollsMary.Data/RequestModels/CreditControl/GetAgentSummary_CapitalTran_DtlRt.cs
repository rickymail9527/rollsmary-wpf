using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetAgentSummary_CapitalTran_DtlRt : BaseListRt {
        /*@pAgentCodeIn			varchar(14),
		@pAgentCName			nvarchar(30),
		@pLineGrp				varchar(50),
		@pType					char(1),
		@pStatus				char(1),
		@pTranType				char(2),
		@pRefNo					varchar(15),
		@pCompNo				int,
		@pCurrCode				CHAR(3),
		@pLocation				VARCHAR(50),
		@pLocationGrp			VARCHAR(15),
		@pFmDate				DATETIME2,
		@pToDate				DATETIME2,
		@pShowStoreOutstanding	char(1),
		@pDayIssueInterest		smallint,
		@pSort					varchar(20),
		@pPageNum				int,
		@pPageSize				int*/

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public char? pType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public char? pShowStoreOutstanding { get; set; }

        [DataMember]
        public short? pDayIssueInterest { get; set; }

        [DataMember]
        public char? pIsInternal { get; set; }
    }
}