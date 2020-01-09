using CRM.Booking.BookingService;
using CRM.Share.Model;
using CRM.Share.ViewModel.UserControls;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;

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

        public static ObservableCollection<Option> GetLookupList(string pType, bool pEmptyOption = true, bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(x => x.wType == pType && x.wStatus == 'A').ToList()) {
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode, IsEnabled = result.wCanSelect == 'Y' });
                    else
                        lookupList.Add(new Option { Title = result.wTitle.Trim(), Key = result.wCode, IsEnabled = result.wCanSelect == 'Y' });
                }
            }
            return lookupList;
        }

        public static string GetPassengerRefNo(string pBookingRefNo, int? pPassengerSeqNo) {
            return string.Format("{0}-{1}", pBookingRefNo, pPassengerSeqNo.GetValueOrDefault().ToString().PadLeft(3, '0'));
        }

        public static void SetTelCountryCode(ref string strTelNumber) {
            if (!string.IsNullOrWhiteSpace(strTelNumber)) {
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

        public static AdditionalExpenseServiceCounter SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountViewModel pUcStrCounterAndAccountVM, UcDebitDateViewModel pUcDebitDateVM, long pEventCodeRid) {
            var _result = new AdditionalExpenseServiceCounter {
                wAccountRequested = pUcStrCounterAndAccountVM.wAccountRequested,
                wDebitStrCounter = pUcStrCounterAndAccountVM.wDebitStrCounter,
                wAssistantBookerPhn = pUcStrCounterAndAccountVM.wAssistantBookerPhn,
                wDebitAccount = pUcStrCounterAndAccountVM.wDebitAccount,
                wDebitAccountName = pUcStrCounterAndAccountVM.wDebitAccountName,
                wClientRequested = pUcStrCounterAndAccountVM.wClientRequested,
                wClientRequestedName = pUcStrCounterAndAccountVM.wClientRequestedName,
                wDebitClientAccount = pUcStrCounterAndAccountVM.wDebitClientAccount,
                wDebitClientAccountName = pUcStrCounterAndAccountVM.wDebitClientAccountName,
                wDepartmentRequested = pUcStrCounterAndAccountVM.wDepartmentRequested,
                wReqStrCounter = pUcStrCounterAndAccountVM.wReqStrCounter,
                wStaffRequested = pUcStrCounterAndAccountVM.wStaffRequested,
                wStaffRequestedName = pUcStrCounterAndAccountVM.wStaffRequestedName,
                wAgentCode1 = pUcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                wAgentCode2 = pUcStrCounterAndAccountVM.UcAgentVM1.wAgentCode,
                wAgentCName1 = pUcStrCounterAndAccountVM.UcAgentVM.wAgentCName,
                wAgentCName2 = pUcStrCounterAndAccountVM.UcAgentVM1.wAgentCName,
                wDeptFollwedCd = pUcStrCounterAndAccountVM.wDeptFollwedCd,
                wStaffTelephone = pUcStrCounterAndAccountVM.wStaffTelephone,
                wStaffFollwedRid = pUcStrCounterAndAccountVM.wStaffFollwedRid,
                wOwnerCode = pUcStrCounterAndAccountVM.wOwnerCode,
                wOwnerAuthTelephone = pUcStrCounterAndAccountVM.wOwnerAuthTelephone,
                wAssistantBooker = pUcStrCounterAndAccountVM.wAssistantBooker,
                wAssistantBookerId = pUcStrCounterAndAccountVM.wAssistantBookerId,
                wAsstBookerEmail = pUcStrCounterAndAccountVM.wAsstBookerEmail,
                wDepositAmt = pUcStrCounterAndAccountVM.wDepositAmt,
                wEventCodeRid = pEventCodeRid,
                wDebitDate = pUcDebitDateVM != null ? pUcDebitDateVM.wDebitDate : DateTime.Now,
                wExpDt = pUcDebitDateVM != null ? pUcDebitDateVM.wExpenseDateTime : DateTime.Now,
            };

            return _result;
        }

        public static Tout CopyTo<Tin, Tout>(Tin instance) where Tin : class where Tout : class, new() {
            return instance == null ? null : JsonConvert.DeserializeObject<Tout>(JsonConvert.SerializeObject(instance));
        }

        public static void GCCollection(int millisecondsTimeout) {
            ThreadPool.QueueUserWorkItem(obj => {
                Thread.Sleep(millisecondsTimeout);
                GC.Collect();
                GC.WaitForFullGCComplete();
                GC.Collect();
            });
        }
    }
}