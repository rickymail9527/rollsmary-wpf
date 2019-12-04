using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {

    public partial class GetAgentSummaryCredit_UpLvl_V3Result {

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
        /// 總批額 股本 + 月息 + 批額 + 公司批額 + 娛樂場批額 
        /// </summary>
        [DataMember]
        public decimal wCredit_Sum { get { return wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt; } set { } }

        /// <summary>
        /// 總借貸(下線已扣股本月息) 股本 + 月息 + 娛樂場 + 批額 + IOU  + 海外 + 營運 + POKER
        /// </summary>
        [DataMember]
        //public decimal wRealOutstanding_Sum { get { return wRealOutstanding_CAPITAL + wRealOutstanding_IO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y; } set { } }
        public decimal wRealOutstanding_Sum { get { return wRealOutstanding_CAPITAL + wRealOutstanding_IO + wRealOutstanding_F + wRealOutstanding_Y; } set { } }
        /// <summary>
        /// 已過期 - 總借貸(下線已扣股本月息) 股本 + 月息 + 娛樂場 + 批額 + IOU + 海外 + 營運 + POKER
        /// </summary>
        [DataMember]
        //public decimal wRealOutstanding_OD_Sum { get { return wRealOutstanding_CAPITAL_OD + wRealOutstanding_IO_OD + wOutstanding_CH_OD + wRealOutstanding_F_OD + wRealOutstanding_Y_OD; } set { } }
        public decimal wRealOutstanding_OD_Sum { get { return wRealOutstanding_CAPITAL_OD + wRealOutstanding_IO_OD + wRealOutstanding_F_OD + wRealOutstanding_Y_OD + wRealOutstanding_POKER_OD; } set { } }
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
        public decimal wTotalRealOutstanding_Sum { get { return wRealOutstanding_Sum + wOutstanding_NSettle; } set { } }
        //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

        [DataMember]
        public decimal wOutstanding_CAPITAL_Bal { get { return (wCreditAmt + wCapitalAmt + wMthInterestAmt + wMasterCasinoCreditAmt) - wTTLOutstanding_CAPITAL; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_Bal { get { return wCreditCapitalAmt - wTTLOutstanding_IO; } set { } }
        [DataMember]
        public decimal wOutstanding_POKER_Bal { get { return wPokerCreditAmt - wTTLOutstanding_POKER; } set { } }
        [DataMember]
        public decimal wOutstanding_CH_Bal { get { return wCashLoanAmt - wTTLOutstanding_CH; } set { } }
        [DataMember]
        public decimal wOutstanding_Y_Bal { get { return wCreditAmtYellow - wTTLOutstanding_Y; } set { } }
        [DataMember]
        public decimal wOutstanding_F_Bal { get { return wCreditAmtForeign - wTTLOutstanding_F; } set { } }




        private decimal RoundDown_10K(decimal pValue) {
            return Math.Floor(pValue / 10000) * 10000;
        }

        [DataMember]
        public bool wIOUOverDue { get { return wRealOutstanding_IO_OD > 0; } set { } }


        //private bool _wShowRemarkBtn = true;
        [DataMember]
        public bool wShowRemarkBtn {
            get { return true; }
            set { }
            // set { _wShowRemarkBtn = value; }
        }

        //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        /* For MarkerDtlV2 ------  RollSource */
        /*
            小數點 Truncate 到萬位 OP#2853

            扣數次序
            睇IOU 額有冇過期

            有
            1. M大數順序(股本>月息)扣數 (介面做)

            冇
            1. 各數各自對扣

            -----------------------------------------------------------

            **********RollSource*********   

            ******無過期    不用M大數對扣 (月息+股本)****** 

                對扣自己額類,       
                就算股本 or 月息爆左, 都不用互扣, 其他額爆左都不用再順扣        
                最後出餘數      
                *下線推上線要順扣爆左果D一次        
            
            ******有過期    ******
                    
            "直接授信/股東CASE:
                如M大數, 大於 月息+股本
                - 公U

                如M大數, 小於 月息+股本, 
                - M大數 減 (股本+月息), 餘額是可出 (股本+月息) 的Total
                - 然後股本, 月息各自扣自己Type M單, 再(1)股本 (2)月息次序出餘數
                - 如果出哂股,月餘數, 其他額都要用公U (即係有過期, 得股,月, 公U可用)"        
                    
            
            "下線 (無股本即是zero) :
                如M大數, 大於 月息+股本
                - 出上線額

                如M大數, 小於 月息+股本, 
                - M大數 減 (股本+月息), 餘額是可出 (股本+月息) 的Total
                - 然後股本, 月息各自扣自己Type M單, 再(1)股本 (2)月息次序出餘數
                - 如果出哂股,月餘數, 其他額都要用上線額 (即係有過期, 得股,月, 上線額可用)

                * U額已簽不用對扣 U額, 因為都是上線的
                eg. Case 1 (上/下線CASE)"       

        */

        #region For MarkerDtlV2 ------  RollSource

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
        public decimal wOrgRealOutstanding_POKER_Bal { get { return wPokerCreditAmt - wOutstanding_POKER; } set { } }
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
        public decimal wRealOutstanding_POKER_Bal {
            //get { return RoundDown_10K(wOrgRealOutstanding_POKER_Bal > 0 ? wOrgRealOutstanding_POKER_Bal : 0); }
            get { return RoundDown_10K(wOrgRealOutstanding_POKER_Bal); }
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

        #endregion

        //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        /* For MarkerDtlV2 ------  IOUSource */
        /*
            小數點 Truncate 到萬位 OP#2853

            扣數次序
            1. 各數各自對扣
            2. CAP + IO + CH 以 股本>月息>娛樂場>批額>IOU 次序對扣
            3. 海外營運 爆數以 IOU>批額>娛樂場>月息>股本 次序對扣

            ******IOU Source******

            無過期 同 有過期都一樣計法              
            對扣自己額類,               
            爆左再 (1)股本(2)月息(3)娛樂場(4)信貸額(5)U可簽 順扣一次                
            最後出餘數, 多左推上上線                
            * 下線U額已簽不用對扣 U額, 因為都是上線的               

        */

        #region For MarkerDtlV2 ------  IOUSource

        [DataMember]
        public decimal wIOUS_OrgRealOutstanding_IO_Bal { get { return wCreditCapitalAmt - wRealOutstanding_IO; } set { } }
        [DataMember]
        public decimal wIOUS_OrgRealOutstanding_CH_Bal { get { return wCashLoanAmt - wOutstanding_CH; } set { } }
        [DataMember]
        public decimal wIOUS_OrgRealOutstanding_POKER_Bal { get { return wPokerCreditAmt - wOutstanding_POKER; } set { } }
        [DataMember]
        public decimal wIOUS_OrgRealOutstanding_Y_Bal { get { return wCreditAmtYellow - wRealOutstanding_Y; } set { } }
        [DataMember]
        public decimal wIOUS_OrgRealOutstanding_F_Bal { get { return wCreditAmtForeign - wRealOutstanding_F; } set { } }

        //各自對扣數字
        private decimal _wIOUS_OrgRealOutstanding_IO_Bal { get { return wIOUS_OrgRealOutstanding_IO_Bal > 0 ? 0 : wIOUS_OrgRealOutstanding_IO_Bal; } }
        private decimal _wIOUS_OrgRealOutstanding_POKER_Bal { get { return wIOUS_OrgRealOutstanding_POKER_Bal > 0 ? 0 : wIOUS_OrgRealOutstanding_POKER_Bal; } }
        private decimal _wIOUS_OrgRealOutstanding_CH_Bal { get { return wIOUS_OrgRealOutstanding_CH_Bal > 0 ? 0 : wIOUS_OrgRealOutstanding_CH_Bal; } }
        private decimal _wIOUS_OrgRealOutstanding_Y_Bal { get { return wIOUS_OrgRealOutstanding_Y_Bal > 0 ? 0 : wIOUS_OrgRealOutstanding_Y_Bal; } }
        private decimal _wIOUS_OrgRealOutstanding_F_Bal { get { return wIOUS_OrgRealOutstanding_F_Bal > 0 ? 0 : wIOUS_OrgRealOutstanding_F_Bal; } }

        #region 第一次扣數

        //股本
        private decimal wIOUS_First_RealOutstanding_CAPITAL_Bal {
            get {
                //之後加總為已扣M 大數
                //再順扣 股本 > 娛樂場額 > 月息 > 批額 > IOU
                return (wCapitalAmt - wRealOutstanding_CAPITAL) + _wIOUS_OrgRealOutstanding_IO_Bal + _wIOUS_OrgRealOutstanding_CH_Bal + _wIOUS_OrgRealOutstanding_POKER_Bal;
            }
        }
        //月息 以扣完股本之後M大數再扣
        [DataMember]
        public decimal wIOUS_First_RealOutstanding_MTHINT_Bal {
            get {
                return wMthInterestAmt + (wIOUS_First_RealOutstanding_CAPITAL_Bal > 0 ? 0 : wIOUS_First_RealOutstanding_CAPITAL_Bal);
            }
            set { }
        }
        //娛樂場額 
        [DataMember]
        public decimal wIOUS_First_RealOutstanding_MASTER_Bal {
            get {
                return wMasterCasinoCreditAmt + (wIOUS_First_RealOutstanding_MTHINT_Bal > 0 ? 0 : wIOUS_First_RealOutstanding_MTHINT_Bal);
            }
            set { }
        }
        //批額
        [DataMember]
        public decimal wIOUS_First_RealOutstanding_CREDIT_Bal {
            get {
                return wCreditAmt + (wIOUS_First_RealOutstanding_MASTER_Bal > 0 ? 0 : wIOUS_First_RealOutstanding_MASTER_Bal);
            }
            set { }
        }
        //IOU 一開始已經先扣對應M數所以要處理
        [DataMember]
        public decimal wIOUS_First_RealOutstanding_IO_Bal {
            get {
                //如果本身有餘額, 加回 否則 直接取用
                if (wIOUS_OrgRealOutstanding_IO_Bal > 0) {
                    return wIOUS_OrgRealOutstanding_IO_Bal + (wIOUS_First_RealOutstanding_CREDIT_Bal > 0 ? 0 : wIOUS_First_RealOutstanding_CREDIT_Bal);
                } else {
                    return (wIOUS_First_RealOutstanding_CREDIT_Bal > 0 ? 0 : wIOUS_First_RealOutstanding_CREDIT_Bal);
                }
            }
            set { }
        }

        #endregion

        #region 第二次扣數
        //IOU
        [DataMember]
        public decimal wIOUS_RealOutstanding_IO_Bal {
            get {
                return wIOUS_First_RealOutstanding_IO_Bal + _wIOUS_OrgRealOutstanding_Y_Bal + _wIOUS_OrgRealOutstanding_F_Bal;
            }
            set { }
        }
        //批額
        [DataMember]
        public decimal wIOUS_RealOutstanding_CREDIT_Bal {
            get {
                return (wIOUS_First_RealOutstanding_CREDIT_Bal > 0 ? wIOUS_First_RealOutstanding_CREDIT_Bal : 0) + (wIOUS_RealOutstanding_IO_Bal > 0 ? 0 : wIOUS_RealOutstanding_IO_Bal);
            }
            set { }
        }
        //娛樂場額 
        [DataMember]
        public decimal wIOUS_RealOutstanding_MASTER_Bal {
            get {
                return (wIOUS_First_RealOutstanding_MASTER_Bal > 0 ? wIOUS_First_RealOutstanding_MASTER_Bal : 0) + (wIOUS_RealOutstanding_CREDIT_Bal > 0 ? 0 : wIOUS_RealOutstanding_CREDIT_Bal);
            }
            set { }
        }
        //月息
        [DataMember]
        public decimal wIOUS_RealOutstanding_MTHINT_Bal {
            get {
                return (wIOUS_First_RealOutstanding_MTHINT_Bal > 0 ? wIOUS_First_RealOutstanding_MTHINT_Bal : 0) + (wIOUS_RealOutstanding_MASTER_Bal > 0 ? 0 : wIOUS_RealOutstanding_MASTER_Bal);
            }
            set { }
        }
        //股本
        [DataMember]
        public decimal wIOUS_RealOutstanding_CAPITAL_Bal {
            get {
                return (wIOUS_First_RealOutstanding_CAPITAL_Bal > 0 ? wIOUS_First_RealOutstanding_CAPITAL_Bal : 0) + (wIOUS_RealOutstanding_MTHINT_Bal > 0 ? 0 : wIOUS_RealOutstanding_MTHINT_Bal);
            }
            set { }
        }
        #endregion

        [DataMember]
        public decimal wIOUS_RealOutstanding_CAPITAL_Bal_Display {
            get { return RoundDown_10K(wIOUS_RealOutstanding_CAPITAL_Bal > 0 ? wIOUS_RealOutstanding_CAPITAL_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_MTHINT_Bal_Display {
            get { return RoundDown_10K(wIOUS_RealOutstanding_MTHINT_Bal > 0 ? wIOUS_RealOutstanding_MTHINT_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_MASTER_Bal_Display {
            get { return RoundDown_10K(wIOUS_RealOutstanding_MASTER_Bal > 0 ? wIOUS_RealOutstanding_MASTER_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_CREDIT_Bal_Display {
            get { return RoundDown_10K(wIOUS_RealOutstanding_CREDIT_Bal > 0 ? wIOUS_RealOutstanding_CREDIT_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_IO_Bal_Display {
            get { return RoundDown_10K(wIOUS_RealOutstanding_IO_Bal > 0 ? wIOUS_RealOutstanding_IO_Bal : 0); }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_CH_Bal_Display {
            get { return wIOUS_OrgRealOutstanding_CH_Bal > 0 ? wIOUS_OrgRealOutstanding_CH_Bal : 0; }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_Y_Bal_Display {
            get { return wIOUS_OrgRealOutstanding_Y_Bal > 0 ? wIOUS_OrgRealOutstanding_Y_Bal : 0; }
            set { }
        }
        [DataMember]
        public decimal wIOUS_RealOutstanding_F_Bal_Display {
            get { return wIOUS_OrgRealOutstanding_F_Bal > 0 ? wIOUS_OrgRealOutstanding_F_Bal : 0; }
            set { }
        }


        #endregion

        //#region  For testing add Poker柴额
        //[DataMember]
        //private char _wPokerPropsUnlimit = 'N';
        //[DataMember]
        //public char wPokerPropsUnlimit {
        //    get {
        //        return _wPokerPropsUnlimit;
        //    }
        //    set {
        //        _wPokerPropsUnlimit = value;
        //    }
        //}

        //[DataMember]
        //private decimal _wPokerPropsCreditAmt = 0;
        //[DataMember]
        //public decimal wPokerPropsCreditAmt {
        //    get {
        //        return _wPokerPropsCreditAmt;
        //    }
        //    set {
        //        _wPokerPropsCreditAmt = value;
        //    }
        //}
        //#endregion
        //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    }
}
