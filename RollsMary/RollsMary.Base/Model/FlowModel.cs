using RollsMary.Share.Models;
using System.ComponentModel;

namespace RollsMary.Base.Model {

    public class FlowModel : ModelBase {

        [DefaultValue(false)]
        public bool pMustInset { get; set; }

        //-------------------------Param For Flow-------------------------------------

        //BPlay
        public string pBPlayRefNo { get; set; }

        public string pCapitalType { get; set; }

        public char pCapLimit { get; set; }

        // TeleBet
        /*
        For New
        Flow A FundInReady
        Flow B PreFundIn

            A數
            
            Capital Tran 
            wTelbSessionID = wSessionID_wTelebetRowID

            IOU Tran
            wTelbSessionID = wSessionID_wTelebetRowID

            Roll Tran
            wTelbSessionID = wTmpSessionID

            IOU Tran Dtl
            wTelbSessionID = wSessionID_wTelebetRowID

            B數
            
            BPlay Tran
            wTelbSessionID = wSessionID_wTelebetRowID

            Capital Tran 
            wTelbSessionID = wSessionID_wTelebetRowID

            IOU Tran
            wTelbSessionID = wSessionID_wTelebetRowID

            Roll Tran
            wTelbSessionID = wTmpSessionID

            IOU Tran Dtl
            wTelbSessionID = wSessionID_wTelebetRowID

        ----------------------------------------------------
        For Edit
        */

        //TeleBet
        //RowID
        public long pTelebetRowID { get; set; }

        //SessionID + RowID
        public string pTelbSessionID { get; set; }

        //SessionID
        public long pSessionID { get; set; }

        //Type
        public string pType { get; set; }

        public string pTelbCreditType { get; set; }

        public string pTelbNotifyAgent { get; set; }

        public string pBPlayRollSource { get; set; }

        public char pRateType { get; set; }

        //CustExtRoll
        //CustExternalRoll - RowID
        public long pCustExternalRollRowID { get; set; }

        //CustExternalRollDtl - RowID
        public long pCustExternalRollDtlRowID { get; set; }


        //SCM V2
        //eTelebetTran - RowID
        public long pTelebetTranRowID { get; set; }

        //eTelebetTranDtl - RowID
        public long pTelebetTranDtlRowID { get; set; }

        public long pCustomerRid { get; set; }


        //PropsChip 
        //ePropsChipTran - RowID
        public long pPropsChipRowID { get; set; }

        public string pSourceCurrCode { get; set; }

        //eTelebetAgentWalletTran RowID
        public long pTelebetWalletRowID { get; set; }

        public string pAgentCodeIn { get; set; }

        /// <summary>
        /// 2019-03-10 修改 ：B數單加彩的話，讓Save Button可以按(按Save的作用是爲了跳過去，這個版面不做任何實質的Save)
        /// </summary>
        public string pRecType { get; set; }

    }
}
