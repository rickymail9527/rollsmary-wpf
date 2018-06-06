using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.Model;
using CRM.Share.ViewModel.UserControls;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.Helper {

    public static class Utils {

        public static List<string> GeTempUsedVoucherNo(ObservableCollection<SeteVoucherResult> VoucherLstData, UcAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM) {
            List<string> _usedVoucherNo = new List<string>();
            if (VoucherLstData != null && VoucherLstData.Count > 0) {
                _usedVoucherNo = VoucherLstData.Where(x => x.RowID == 0).Select(x => x.wVoucherNo).ToList();
            }
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                foreach (AdditionalExpensesDetails item in ucAdditionalExpensesLstVM.AdditionalExpensesList) {
                    List<string> tempUsedVoucherNo = new List<string>();
                    if (item.pVoucherList != null && item.pVoucherList.Count > 0) {
                        tempUsedVoucherNo = item.pVoucherList.Where(x => x.RowID == 0).Select(x => x.wVoucherNo).ToList();
                        if (tempUsedVoucherNo != null && tempUsedVoucherNo.Count > 0) {
                            _usedVoucherNo.AddRange(tempUsedVoucherNo);
                        }
                    }
                }
            }
            return _usedVoucherNo;
        }

        public static List<VoucherDetails> GetVoucherLst(GeteVoucherRp eVoucherLst) {
            List<VoucherDetails> _voucherDetailLst = new List<VoucherDetails>();
            if (eVoucherLst != null && eVoucherLst.wLst != null) {
                VoucherDetails _vd;
                foreach (GeteVoucherResult item in eVoucherLst.wLst) {
                    _vd = new VoucherDetails();
                    _vd.RowID = item.RowID;
                    _vd.wBookingRid = item.wBookingRid;
                    _vd.wVoucherRid = item.wVoucherRid;
                    _vd.wVoucherNo = item.wVoucherNo;
                    _vd.wVoucherType = item.wVoucherType;
                    _vd.wAmount = item.wAmount;
                    _vd.wServiceCounterName = item.wServiceCounterName;
                    _vd.wServiceCounterRid = item.wServiceCounterRid;
                    _vd.wLineGrp = item.wLineGrp;
                    _vd.wCurrCode = item.wCurrCode;
                    _vd.wRemark = item.wRemark;
                    _vd.wTicketType = item.wVoucherType;
                    _vd.wSeqNo = item.wSeqNo;
                    _vd.wStatus = item.wStatus;
                    _vd.wCrtDt = item.wCrtDt;
                    _vd.wCrtBy = item.wCrtBy;
                    _vd.wUpdBy = item.wUpdBy;
                    _vd.wUpdDt = item.wUpdDt;
                    _voucherDetailLst.Add(_vd);
                }
            }
            return _voucherDetailLst;
        }

        public static bool IsExistWithoutSave() {
            if (MessageBox.Show(Lang.msgConfirmExitWithoutSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes))
                return true;
            else
                return false;
        }

        public static ObservableCollection<Option> GetLookupList(string pType, bool pEmptyOption = true, bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(x => x.wType == pType && x.wStatus == 'A').ToList()) {
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode });
                    else
                        lookupList.Add(new Option { Title = result.wTitle.Trim(), Key = result.wCode });
                }
            }
            return lookupList;
        }

        public static string GetPassengerRefNo(string pBookingRefNo, int? pPassengerSeqNo) {
            return string.Format("{0}-{1}", pBookingRefNo, pPassengerSeqNo.GetValueOrDefault().ToString().PadLeft(3, '0'));
        }

        public static void SetTelCountryCode(ref string strTelNumber) {
            if (!string.IsNullOrEmpty(strTelNumber)) {
                strTelNumber = strTelNumber.Trim();
                strTelNumber = string.Format("{0}{1}", "+853", strTelNumber);
                if (!(strTelNumber.IndexOf("+", 0) >= 0)) {
                    strTelNumber = "+" + strTelNumber;
                }
                if ((strTelNumber.Length > 3) && !(strTelNumber.IndexOf("-", 0) >= 0)) {
                    strTelNumber = strTelNumber.Substring(0, 4) + "-" + strTelNumber.Substring(4);
                }
            }
        }

        #region Additional Expenses

        public static ObservableCollection<SeteVoucherResult> LoadVoucherForDelete(long pBookingRid, IBookingRepository pRepository) {
            ObservableCollection<SeteVoucherResult> _voucherLstData = new ObservableCollection<SeteVoucherResult>();
            GeteVoucherRp _eVoucherLst = pRepository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
            if (_eVoucherLst.wRecordCount > 0) {
                SeteVoucherResult rt;
                foreach (GeteVoucherResult item in _eVoucherLst.wLst.ToList()) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wStatus = "T";
                    rt.wUpdBy = item.wUpdBy;
                    _voucherLstData.Add(rt);
                }
            } else {
                _voucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
            return _voucherLstData;
        }

        public static void SetAdditionalExpensesDetailsForDelete(AdditionalExpensesDetails result, ref ActionBookingAdditionalExpensesRt actionAdditionalExpensesResult) {
            actionAdditionalExpensesResult.pAdditionalExpenseResult = new GetAdditionalExpenseResult();
            actionAdditionalExpensesResult.pAdditionalExpenseResult.RowID = result.RowID;
            actionAdditionalExpensesResult.pAdditionalExpenseResult.wBookingRefRid = result.wBookingRefRid;
            actionAdditionalExpensesResult.pAdditionalExpenseResult.wBookingStatus = result.wBookingStatus == "C" ? "RF" : "CL";
            actionAdditionalExpensesResult.pAdditionalExpenseResult.wOldBookingStatus = result.wBookingStatus;

            actionAdditionalExpensesResult.pAdditionalExpenseResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
            actionAdditionalExpensesResult.pAdditionalExpenseResult.wStatus = 'T';
            actionAdditionalExpensesResult.pAdditionalExpenseResult.wUpdDt = DateTime.Now;
            actionAdditionalExpensesResult.pAdditionalExpenseResult.wIsUseBlackCard = result.wIsUseBlackCard;

            actionAdditionalExpensesResult.pBookingResult = new SetBookingResult();
            actionAdditionalExpensesResult.pBookingResult.RowID = result.wBookingRefRid;
            actionAdditionalExpensesResult.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
            actionAdditionalExpensesResult.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
            actionAdditionalExpensesResult.pBookingResult.wBookingStatus = "DL";
        }

        public static AdditionalExpenseServiceCounter SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountViewModel pUcStrCounterAndAccountVM,
            UcDebitDateViewModel pUcDebitDateVM, long pEventCodeRid) {
            AdditionalExpenseServiceCounter _result = new AdditionalExpenseServiceCounter();
            _result.wAccountRequested = pUcStrCounterAndAccountVM.wAccountRequested;
            _result.wDebitStrCounter = pUcStrCounterAndAccountVM.wDebitStrCounter;

            _result.wAssistantBooker = pUcStrCounterAndAccountVM.ComboText;
            _result.wAssistantBookerPhn = pUcStrCounterAndAccountVM.wAssistantBookerPhn;

            _result.wDebitAccount = pUcStrCounterAndAccountVM.wDebitAccount;
            _result.wDebitAccountName = pUcStrCounterAndAccountVM.wDebitAccountName;

            _result.wClientRequested = pUcStrCounterAndAccountVM.wClientRequested;
            _result.wClientRequestedName = pUcStrCounterAndAccountVM.wClientRequestedName;

            _result.wDebitClientAccount = pUcStrCounterAndAccountVM.wDebitClientAccount;
            _result.wDebitClientAccountName = pUcStrCounterAndAccountVM.wDebitClientAccountName;

            _result.wDepartmentRequested = pUcStrCounterAndAccountVM.wDepartmentRequested;
            _result.wReqStrCounter = pUcStrCounterAndAccountVM.wReqStrCounter;
            _result.wStaffRequested = pUcStrCounterAndAccountVM.wStaffRequested;
            _result.wStaffRequestedName = pUcStrCounterAndAccountVM.wStaffRequestedName;

            _result.wAgentCode1 = pUcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            _result.wAgentCode2 = pUcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            _result.wAgentCName1 = pUcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            _result.wAgentCName2 = pUcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;
            if (pUcDebitDateVM != null) {
                _result.wDebitDate = pUcDebitDateVM.wDebitDate;
                _result.wExpDt = pUcDebitDateVM.wExpenseDateTime;
            } else {
                _result.wDebitDate = DateTime.Now;
                _result.wExpDt = DateTime.Now;
            }
            _result.wDeptFollwedCd = pUcStrCounterAndAccountVM.wDeptFollwedCd;
            _result.wStaffTelephone = pUcStrCounterAndAccountVM.wStaffTelephone;
            _result.wStaffFollwedRid = pUcStrCounterAndAccountVM.wStaffFollwedRid;
            _result.wOwnerCode = pUcStrCounterAndAccountVM.wOwnerCode;
            _result.wOwnerAuthTelephone = pUcStrCounterAndAccountVM.wOwnerAuthTelephone;
            _result.wAssistantBooker = pUcStrCounterAndAccountVM.wAssistantBooker;
            _result.wAssistantBookerId = pUcStrCounterAndAccountVM.wAssistantBookerId;
            _result.wAssistantBookerPhn = pUcStrCounterAndAccountVM.wAssistantBookerPhn;
            _result.wAsstBookerEmail = pUcStrCounterAndAccountVM.wAsstBookerEmail;
            _result.wEventCodeRid = pEventCodeRid;
            _result.wDepositAmt = pUcStrCounterAndAccountVM.wDepositAmt;

            return _result;
        }

        #endregion Additional Expenses

        public static Tout CopyTo<Tin, Tout>(Tin instance) where Tin : class where Tout : class, new() {
            return instance == null ? null : JsonConvert.DeserializeObject<Tout>(JsonConvert.SerializeObject(instance));
        }
    }
}