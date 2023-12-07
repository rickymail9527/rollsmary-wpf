using System;
using System.Runtime.Serialization;
using System.Windows.Media;

namespace RollsMary.Data.DataContext.SMSContext {

    public partial class GetAgentSummaryCredit_UpLvl_V2Result {

        [DataMember]
        public decimal wOutstanding_CAPITAL { get { return wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wOutstanding_CAPITAL_N { get { return wOutstanding_CAP_N + wOutstanding_MTH_N + wOutstanding_MASTER_N + wOutstanding_CREDIT_N; } set { } }
        [DataMember]
        public decimal wOutstanding_CAPITAL_OD { get { return wOutstanding_CAP_OD + wOutstanding_MTH_OD + wOutstanding_MASTER_OD + wOutstanding_CREDIT_OD; } set { } }

        [DataMember]
        public decimal wTTLOutstanding_CAPITAL { get { return wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_CAPITAL_N { get { return wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_CAPITAL_OD { get { return wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD; } set { } }

        [DataMember]
        public decimal wRealOutstanding_CAPITAL { get { return wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wRealOutstanding_CAPITAL_N { get { return wRealOutstanding_CAP_N + wRealOutstanding_MTH_N + wRealOutstanding_MASTER_N + wRealOutstanding_CREDIT_N; } set { } }
        [DataMember]
        public decimal wRealOutstanding_CAPITAL_OD { get { return wRealOutstanding_CAP_OD + wRealOutstanding_MTH_OD + wRealOutstanding_MASTER_OD + wRealOutstanding_CREDIT_OD; } set { } }

        //------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

        [DataMember]
        public decimal wOutstanding_IO { get { return wOutstanding_IOU + wOutstanding_CIO; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_N { get { return wOutstanding_IOU_N + wOutstanding_CIO_N; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_OD { get { return wOutstanding_IOU_OD + wOutstanding_CIO_OD; } set { } }

        [DataMember]
        public decimal wTTLOutstanding_IO { get { return wTTLOutstanding_IOU + wTTLOutstanding_CIO; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_IO_N { get { return wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_IO_OD { get { return wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD; } set { } }

        [DataMember]
        public decimal wRealOutstanding_IO { get { return wRealOutstanding_IOU + wRealOutstanding_CIO; } set { } }
        [DataMember]
        public decimal wRealOutstanding_IO_N { get { return wRealOutstanding_IOU_N + wRealOutstanding_CIO_N; } set { } }
        [DataMember]
        public decimal wRealOutstanding_IO_OD { get { return wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD; } set { } }

        //------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

        /// <summary>
        /// 總批額 股本 + 月息 + 批額 + 公司批額 + 娛樂場批額 + 海外 + 營運
        /// </summary>
        [DataMember]
        public decimal wCredit_Sum { get { return wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt; } set { } }

        /// <summary>
        /// 總借貸(下線已扣股本月息) 股本 + 月息 + 娛樂場 + 批額 + IOU + 個人 + 海外 + 營運
        /// </summary>
        [DataMember]
        public decimal wRealOutstanding_Sum { get { return wRealOutstanding_CAPITAL + wRealOutstanding_IO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y; } set { } }

        /// <summary>
        /// 已過期 - 總借貸(下線已扣股本月息) 股本 + 月息 + 娛樂場 + 批額 + IOU + 個人 + 海外 + 營運
        /// </summary>
        [DataMember]
        public decimal wRealOutstanding_OD_Sum { get { return wRealOutstanding_CAPITAL_OD + wRealOutstanding_IO_OD + wOutstanding_CH_OD + wRealOutstanding_F_OD + wRealOutstanding_Y_OD; } set { } }

        /// <summary>
        /// 剩餘批額
        /// </summary>
        [DataMember]
        public decimal wOverOutstanding { get { return wCredit_Sum - wRealOutstanding_Sum; } set { } }

        /// <summary>
        /// 未結算 - 海外 + 營運
        /// </summary>
        [DataMember]
        public decimal wOutstanding_NSettle { get { return wTTLOutstanding_F_NSettle + wTTLOutstanding_Y_NSettle; } set { } }

        /// <summary>
        /// 暫存/未取 - 海外 + 營運
        /// </summary>
        [DataMember]
        public decimal wOutstanding_Store { get { return (wTTLOutstanding_F_Store + wTTLOutstanding_Y_Store) * -1; } set { } }


        [DataMember]
        public decimal wOutstanding_CAP_Bal { get { return (wCreditAmt + wCapitalAmt  + wMthInterestAmt + wMasterCasinoCreditAmt) - wTTLOutstanding_CAPITAL; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_Bal { get { return wCreditCapitalAmt - wTTLOutstanding_IO; } set { } }
        [DataMember]
        public decimal wOutstanding_CH_Bal { get { return wCashLoanAmt - wTTLOutstanding_CH; } set { } }
        [DataMember]
        public decimal wOutstanding_Y_Bal { get { return wCreditAmtYellow - wTTLOutstanding_Y; } set { } }
        [DataMember]
        public decimal wOutstanding_F_Bal { get { return wCreditAmtForeign - wTTLOutstanding_F; } set { } }


        [DataMember]
        public decimal wOutstanding_CAP_OD_Bal { get { return (wCreditAmt + wCapitalAmt  + wMthInterestAmt + wMasterCasinoCreditAmt) - wTTLOutstanding_CAPITAL_OD; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_OD_Bal { get { return wCreditCapitalAmt - wTTLOutstanding_IO_OD; } set { } }
        [DataMember]
        public decimal wOutstanding_CH_OD_Bal { get { return wCashLoanAmt - wTTLOutstanding_CH_OD; } set { } }
        [DataMember]
        public decimal wOutstanding_Y_OD_Bal { get { return wCreditAmtYellow - wTTLOutstanding_Y_OD; } set { } }
        [DataMember]
        public decimal wOutstanding_F_OD_Bal { get { return wCreditAmtForeign - wTTLOutstanding_F_OD; } set { } }


        //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        /* For MarkerDtlV2 Version 1 */
        /*
            小數點 Truncate 到萬位 OP#2853

            扣數次序
            1. 各數各自對扣
            2. CAP + IO + CH 以 股本>娛樂場>月息>批額>IOU 次序對扣
            3. 海外營運 爆數以 IOU>批額>月息>娛樂場>股本 次序對扣
        */

        /*
        private decimal RoundDown_10K(decimal pValue) {
            return Math.Floor(pValue / 10000) * 10000;
        }

        [DataMember]
        public bool wIOUOverDue { get { return wTTLOutstanding_IO_OD > 0; } set { } }

        [DataMember]
        public decimal wOrgRealOutstanding_IO_Bal { get { return wCreditCapitalAmt - wRealOutstanding_IO; } set { } }
        [DataMember]
        public decimal wRealOutstanding_CH_Bal { get { return wCashLoanAmt - wOutstanding_CH; } set { } }
        [DataMember]
        public decimal wRealOutstanding_Y_Bal { get { return wCreditAmtYellow - wRealOutstanding_Y; } set { } }
        [DataMember]
        public decimal wRealOutstanding_F_Bal { get { return wCreditAmtForeign - wRealOutstanding_F; } set { } }

        //各自對扣數字
        private decimal _wOrgRealOutstanding_IO_Bal { get { return wOrgRealOutstanding_IO_Bal > 0 ? 0 : wOrgRealOutstanding_IO_Bal; } }
        private decimal _wOrgRealOutstanding_CH_Bal { get { return wRealOutstanding_CH_Bal > 0 ? 0 : wRealOutstanding_CH_Bal; } }
        private decimal _wOrgRealOutstanding_Y_Bal { get { return wRealOutstanding_Y_Bal > 0 ? 0 : wRealOutstanding_Y_Bal; } }
        private decimal _wOrgRealOutstanding_F_Bal { get { return wRealOutstanding_F_Bal > 0 ? 0 : wRealOutstanding_F_Bal; } }

        #region 第一次扣數

        //股本
        private decimal wFirst_RealOutstanding_CAPITAL_Bal {
            get {
                //之後加總為已扣M 大數
                //再順扣 股本 > 娛樂場額 > 月息 > 批額 > IOU
                return (wCapitalAmt  - wRealOutstanding_CAP) + _wOrgRealOutstanding_IO_Bal + _wOrgRealOutstanding_CH_Bal;
            }
        }
        //娛樂場額 以扣完股本之後M大數再扣
        private decimal wFirst_RealOutstanding_MASTER_Bal {
            get {
                return wMasterCasinoCreditAmt + (wFirst_RealOutstanding_CAPITAL_Bal > 0 ? 0 : wFirst_RealOutstanding_CAPITAL_Bal);
            }
        }
        //月息
        private decimal wFirst_RealOutstanding_MTHINT_Bal {
            get {
                return wMthInterestAmt + (wFirst_RealOutstanding_MASTER_Bal > 0 ? 0 : wFirst_RealOutstanding_MASTER_Bal);
            }
        }
        //批額
        private decimal wFirst_RealOutstanding_CREDIT_Bal {
            get {
                return wCreditAmt + (wFirst_RealOutstanding_MTHINT_Bal > 0 ? 0 : wFirst_RealOutstanding_MTHINT_Bal);
            }
        }
        //IOU 一開始已經先扣對應M數所以要處理
        private decimal wFirst_RealOutstanding_IO_Bal {
            get {
                //如果本身有餘額, 加回 否則 直接取用
                if (wOrgRealOutstanding_IO_Bal > 0) {
                    return wOrgRealOutstanding_IO_Bal + (wFirst_RealOutstanding_CREDIT_Bal > 0 ? 0 : wFirst_RealOutstanding_CREDIT_Bal);
                } else {
                    return (wFirst_RealOutstanding_CREDIT_Bal > 0 ? 0 : wFirst_RealOutstanding_CREDIT_Bal);
                }
            }
        }

        #endregion

        #region 第二次扣數
        //IOU
        [DataMember]
        public decimal wRealOutstanding_IO_Bal {
            get {
                return wFirst_RealOutstanding_IO_Bal + _wOrgRealOutstanding_Y_Bal + _wOrgRealOutstanding_F_Bal;
            }
            set { }
        }
        //批額
        [DataMember]
        public decimal wRealOutstanding_CREDIT_Bal {
            get {
                return (wFirst_RealOutstanding_CREDIT_Bal > 0 ? wFirst_RealOutstanding_CREDIT_Bal : 0) + (wRealOutstanding_IO_Bal > 0 ? 0 : wRealOutstanding_IO_Bal);
            }
            set { }
        }
        //月息
        [DataMember]
        public decimal wRealOutstanding_MTHINT_Bal {
            get {
                return (wFirst_RealOutstanding_MTHINT_Bal > 0 ? wFirst_RealOutstanding_MTHINT_Bal : 0) + (wRealOutstanding_CREDIT_Bal > 0 ? 0 : wRealOutstanding_CREDIT_Bal);
            }
            set { }
        }
        //娛樂場額 
        [DataMember]
        public decimal wRealOutstanding_MASTER_Bal {
            get {
                return (wFirst_RealOutstanding_MASTER_Bal > 0 ? wFirst_RealOutstanding_MASTER_Bal : 0) + (wRealOutstanding_MTHINT_Bal > 0 ? 0 : wRealOutstanding_MTHINT_Bal);
            }
            set { }
        }
        //股本
        [DataMember]
        public decimal wRealOutstanding_CAPITAL_Bal {
            get {
                return (wFirst_RealOutstanding_CAPITAL_Bal > 0 ? wFirst_RealOutstanding_CAPITAL_Bal : 0) + (wRealOutstanding_MASTER_Bal > 0 ? 0 : wRealOutstanding_MASTER_Bal);
            }
            set { }
        }
        #endregion

        [DataMember]
        public decimal wRealOutstanding_CAPITAL_Bal_Display {
            get { return RoundDown_10K(wRealOutstanding_CAPITAL_Bal > 0 ? wRealOutstanding_CAPITAL_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_MASTER_Bal_Display {
            get { return RoundDown_10K(wRealOutstanding_MASTER_Bal > 0 ? wRealOutstanding_MASTER_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_MTHINT_Bal_Display {
            get { return RoundDown_10K(wRealOutstanding_MTHINT_Bal > 0 ? wRealOutstanding_MTHINT_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_CREDIT_Bal_Display {
            get { return RoundDown_10K(wRealOutstanding_CREDIT_Bal > 0 ? wRealOutstanding_CREDIT_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_IO_Bal_Display {
            get { return RoundDown_10K(wRealOutstanding_IO_Bal > 0 ? wRealOutstanding_IO_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_CH_Bal_Display {
            get { return wRealOutstanding_CH_Bal > 0 ? wRealOutstanding_CH_Bal : 0; }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_Y_Bal_Display {
            get { return wRealOutstanding_Y_Bal > 0 ? wRealOutstanding_Y_Bal : 0; }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_F_Bal_Display {
            get { return wRealOutstanding_F_Bal > 0 ? wRealOutstanding_F_Bal : 0; }
            set { }
        }
        */

        //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        /* For MarkerDtlV2 Version 2 */
        /*
            小數點 Truncate 到萬位 OP#2853

            扣數次序
            睇IOU 額有冇過期

            有
            1. M大數順序(股本>月息)扣數 (介面做)

            冇
            1. 各數各自對扣
            

        */

        private decimal RoundDown_10K(decimal pValue) {
            return Math.Floor(pValue / 10000) * 10000;
        }

        [DataMember]
        public bool wIOUOverDue { get { return wRealOutstanding_CIO_OD > 0; } set { } }

        [DataMember]
        public string wCIOOverdueColor { get { return wIOUOverDue ? "Yellow" : "#F5F5F5"; } set { } }

        [DataMember]
        public decimal wOrgRealOutstanding_CAP_Bal { get { return wCapitalAmt - wRealOutstanding_CAP; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_MTH_Bal { get { return wMthInterestAmt - wRealOutstanding_MTH; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_MASTER_Bal { get { return wMasterCasinoCreditAmt - wRealOutstanding_MASTER; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_CREDIT_Bal { get { return wCreditAmt - wRealOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_IO_Bal { get { return wCreditCapitalAmt - wRealOutstanding_IO; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_CH_Bal { get { return wCashLoanAmt - wOutstanding_CH; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_Y_Bal { get { return wCreditAmtYellow - wRealOutstanding_Y; } set { } }
        [DataMember]
        public decimal wOrgRealOutstanding_F_Bal { get { return wCreditAmtForeign - wRealOutstanding_F; } set { } }

           

        [DataMember]
        public decimal wRealOutstanding_CAP_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_CAP_Bal > 0 ? wOrgRealOutstanding_CAP_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_CAP_Bal); } 
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_MTHINT_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_MTH_Bal > 0 ? wOrgRealOutstanding_MTH_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_MTH_Bal); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_MASTER_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_MASTER_Bal > 0 ? wOrgRealOutstanding_MASTER_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_MASTER_Bal); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_CREDIT_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_CREDIT_Bal > 0 ? wOrgRealOutstanding_CREDIT_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_CREDIT_Bal); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_IO_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_IO_Bal > 0 ? wOrgRealOutstanding_IO_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_IO_Bal); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_CH_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_CH_Bal > 0 ? wOrgRealOutstanding_CH_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_CH_Bal); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_Y_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_Y_Bal > 0 ? wOrgRealOutstanding_Y_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_Y_Bal); }
            set { }
        }
        [DataMember]
        public decimal wRealOutstanding_F_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_F_Bal > 0 ? wOrgRealOutstanding_F_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_F_Bal); }
            set { }
        }
    }
}