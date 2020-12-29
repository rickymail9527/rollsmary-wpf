using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetChipTranRt : BaseListRt {
        /*	@pAgentCodeIn		VARCHAR(14),
    @pAgentCName	nvarchar(30),
    @pLineGrp		varchar(50),
    @pLocation			VARCHAR(50),
    @pLocationGrp	VARCHAR(15),
    @pCompNo			INT,
    @pCurrCode			CHAR(3),
    @pFmDate			DATETIME2,
    @pToDate			DATETIME2,
    @pType				CHAR(1),
    @pTranType			VARCHAR(2),
    @pStatus			CHAR(1),
    @pSort			    varchar(20),
    @pPageNum		    int,
    @pPageSize		    int*/

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public char? pType { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pDepositor { get; set; }

        [DataMember]
        public string pIsInternal { get; set; }

        [DataMember]
        public string pIsIncForeignGrp { get; set; }

        [DataMember]
        public string pIsShowBPlay_B { get; set; }

        [DataMember]
        public string pIsSysTran { get; set; }
    }
}