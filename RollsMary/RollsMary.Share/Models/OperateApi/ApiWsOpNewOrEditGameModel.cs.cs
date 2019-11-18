using System.Collections.Generic;


namespace RollsMary.Share.Models {
    public class ApiWsOpNewOrEditGameModel : ApiWsOpBaseModel {
        public string pRefNoOutside { get; set; }

        public int pSeqNo { get; set; }

        public string pAgentCode { get; set; }

        public string pAgentName { get; set; }

        public string pGameSiteName { get; set; }

        public decimal pGameSiteTax { get; set; }

        public string pTableName { get; set; }

        public string pPlayType { get; set; }

        public string pCommType { get; set; }

        public decimal pCommRate { get; set; }

        public decimal pCompCommRate { get; set; }

        public decimal pCapitalAmt { get; set; }

        public string pCapitalCurrCode { get; set; }

        public decimal pCapitalFxRate { get; set; }

        public decimal pCapitalFxRateDiv { get; set; }

        public decimal pCapitalToCompFxRate { get; set; }

        public decimal pCapitalToCompFxRateDiv { get; set; }

        public decimal pCustAmt { get; set; }

        public string pCustCurrCode { get; set; }

        public decimal pCustFxRate { get; set; }

        public decimal pCustFxRateDiv { get; set; }

        public decimal pCustToCompFxRate { get; set; }

        public decimal pCustToCompFxRateDiv { get; set; }

        public decimal pMultiplyOutside { get; set; }

        public decimal pMultiply { get; set; }

        public string pRemark { get; set; }

        public string pOpCompGroup { get; set; }

        public string pFromCompGroup { get; set; }

        public List<WsOperateTranCompModel> pCompLst { get; set; }

        public List<WsOperateTranCustHisModel> pCustHisLst { get; set; }

        public string pJsonCompLst { get; set; }

        public string pJsonCustHisLst { get; set; }

        public string pIsAllowSubmitRatio { get; set; }

        public string pOpenBalanceRemark { get; set; }

        public string pGunterID { get; set; }

        public string pGunterLogin { get; set; }

        public string pGunterPassword { get; set; }
    }
}
