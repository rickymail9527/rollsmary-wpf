using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Media;

namespace RollsMary.VIP.Helper {
    public static class OptionLst {
        public static ObservableCollection<Option> GetCRMLookup(string pType, bool pEmptyOption = true, bool pShowCodeTitle = true) {
            var _lst = new ObservableCollection<Option>();
            if (pEmptyOption)
                _lst.Add(new Option { Title = string.Empty, Key = string.Empty });

            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(x => x.wType == pType && x.wStatus == 'A').OrderBy(item => item.wSeqNo))
                    _lst.Add(new Option { Title = pShowCodeTitle ? (item.wCode + " - " + item.wTitle) : item.wTitle, Key = item.wCode });
            }

            return _lst;
        }

        public static ReadOnlyCollection<Option> LoadAuthIdentity() {
            return new ReadOnlyCollection<Option>(new[] {
                new Option { Key = AUTH_IDENTITY.AUTH, Title = Lang.AuthIdentityAUTH },
                new Option { Key = AUTH_IDENTITY.BOSS, Title = Lang.AuthIdentityBOSS },
                new Option { Key = AUTH_IDENTITY.CLIENT, Title = Lang.AuthIdentityCLIENT },
                new Option { Key = AUTH_IDENTITY.FAMILY, Title = Lang.AuthIdentityFAMILY },
                new Option { Key = AUTH_IDENTITY.OWNER, Title = Lang.AuthIdentityOWNER },
                new Option { Key = AUTH_IDENTITY.PARTNER, Title = Lang.AuthIdentityPARTNER },
                new Option { Key = AUTH_IDENTITY.STAFF, Title = Lang.AuthIdentitySTAFF },
                new Option { Key = AUTH_IDENTITY.WARRANTOR, Title = Lang.AuthIdentityWARRANTOR },
                new Option { Key = AUTH_IDENTITY.ASSISTANT, Title = Lang.AuthIdentityASSISTANT },
                new Option { Key = AUTH_IDENTITY.MARKETNG, Title = Lang.AuthIdentityMARKETING },
                new Option { Key = AUTH_IDENTITY.DIRECTOR, Title = Lang.AuthIdentityDIRECTOR }
            });
        }

        public static ReadOnlyCollection<Option> LoadCalendarType(bool pEmptyOption = false) {
            return pEmptyOption ? new ReadOnlyCollection<Option>(new[] {
                new Option { Key = string.Empty, Title = string.Empty },
                new Option { Key = "Solar", Title = Lang.txtSolarCalendarType },
                new Option { Key = "Lunar", Title = Lang.txtLunarCalendarType }
            }) : new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "Solar", Title = Lang.txtSolarCalendarType },
                new Option { Key = "Lunar", Title = Lang.txtLunarCalendarType }
            });
        }

        public static ReadOnlyCollection<Option> LoadGender(bool pEmptyOption = false, bool pShowCodeTile = true) {
            return pEmptyOption ? new ReadOnlyCollection<Option>(new[] {
                new Option { Key = string.Empty, Title = string.Empty },
                new Option { Key = "M", Title = (pShowCodeTile ? "Male - " : "") + Lang.txtSexOptM},
                new Option { Key = "F", Title = (pShowCodeTile ? "Femal - " : "") + Lang.txtSexOptF },
            }) : new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "M", Title = (pShowCodeTile ? "Male - " : "") + Lang.txtSexOptM},
                new Option { Key = "F", Title = (pShowCodeTile ? "Femal - " : "") + Lang.txtSexOptF },
            });
        }

        public static ReadOnlyCollection<Option> LoadGiftStatus(bool pEmptyOption) {
            var _lst = new List<Option> {
                new Option { Key = "N", Title = Lang.txtUnPresentTitle, wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = Lang.txtIsPresentTitle, wDescr = "#FF347BCC" }
            };

            if (pEmptyOption)
                _lst.Insert(0, new Option { Key = string.Empty, Title = string.Empty, wDescr = "#00000000" });

            _lst.Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> LoadGiftType(bool pEmptyOption) {
            var _giftTypeLst = OptionLst.GetCRMLookup("BIRTHDAY_GIFT_TYPE", false, false);
            var _giftTypeColorLst = OptionLst.GetCRMLookup("BIRTHDAY_GIFT_TYPE_COLOR", false, false);

            if (pEmptyOption)
                _giftTypeLst.Insert(0, new Option { Key = string.Empty, Title = string.Empty, wDescr = "#00000000" });

            _giftTypeLst.Foreach(item => {
                item.wDescr = _giftTypeColorLst.FirstOrDefault(x => x.Key == item.Key)?.Title ?? "#000000";
                item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr));
            });

            return new ReadOnlyCollection<Option>(_giftTypeLst);
        }

        public static ReadOnlyCollection<Option> LoadBirthdayDept(bool pEmptyOption = true) {
            var _deptLst = SysInfo.Department.Where(item => (item.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && item.wIsRealDept == 'Y')
                                             .Where(item => item.wCode == "HOUSEKEEPER" || item.wCode == "DEVELOP")
                                             .OrderByDescending(item => item.wCode)
                                             .Select(item => new Option() {
                                                 Key = item.wCode == "HOUSEKEEPER" ? "VIP" : "MD",
                                                 KeyID = item.RowID,
                                                 Title = item.wCName
                                             })
                                             .ToList();
            if (pEmptyOption)
                _deptLst.Insert(0, new Option { Key = string.Empty, KeyID = 0, Title = string.Empty });

            _deptLst.Foreach(item => {
                item.wDescr = item.Key == "MD" ? "#FFF5A623" : "#FFB5A77E";
                item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr));
            });

            return new ReadOnlyCollection<Option>(_deptLst);
        }

        public static ReadOnlyCollection<Option> LoadApprovedStatus(bool pEmptyOption) {
            var _lst = new List<Option>{
                new Option { Key = "N", Title = Lang.txtNotApprove, wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = Lang.txtIsApprove, wDescr = "#FF347BCC" }
            };

            if (pEmptyOption)
                _lst.Insert(0, new Option { Key = string.Empty, Title = string.Empty, wDescr = "#00000000" });

            _lst.Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> LoadSMSStatus() {
            var _lst = new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "N", Title = Lang.txtNotYetSend, wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = Lang.txtAlreadySend, wDescr = "#FF347BCC" }
            });

            _lst.Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)));

            return _lst;
        }

        public static ReadOnlyCollection<Option> LoadYNLst(bool pEmptyOption) {
            return pEmptyOption ? new ReadOnlyCollection<Option>(new[] {
                new Option { Key = string.Empty, Title = string.Empty },
                new Option { Key = "N", Title = Lang.global_txtNo },
                new Option { Key = "Y", Title = Lang.global_txtYes }
            }) : new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "N", Title = Lang.global_txtNo },
                new Option { Key = "Y", Title = Lang.global_txtYes }
            });
        }

        public static ReadOnlyCollection<Option> LoadRelationship(bool pEmptyOption, bool pShowCodeTitle = false) {
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("VIP_PERSON_RELATIONSHIP", pEmptyOption, pShowCodeTitle));
        }

        public static ReadOnlyCollection<Option> LoadBirthdayRegion(bool pAllRegion) {
            var _regionLst = OptionLst.GetCRMLookup("BIRTHDAY_REGION", false, false);
            if (pAllRegion)
                _regionLst.Insert(0, new Option { Key = string.Empty, Title = Lang.txtAllRegionTitle });

            return new ReadOnlyCollection<Option>(_regionLst);
        }

        public static ReadOnlyCollection<Option> LoadContactWay(bool pEmptyOption) {
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("VIP_PERSON_CONTACTWAY", pEmptyOption, false));
        }

        public static ReadOnlyCollection<Option> LoadBirthdayCurrency(bool pEmptyOption) {
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("BIRTHDAY_CURRENCY", pEmptyOption, false));
        }

        public static ReadOnlyCollection<Option> LoadBirthdaySource(bool pEmptyOption) {
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("VIP_BIRTHDAY_SOURCE", pEmptyOption, false));
        }

        public static ReadOnlyCollection<Option> LoadPersonIdentity(bool pEmptyOption) {
            var _lst = new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("VIP_PERSON_IDENTITY", pEmptyOption, false));
            _lst.Foreach(item => item.IsEnabled = item.Key != "OWNER" && item.Key != "BOSS" && item.Key != "AUTH" && item.Key != "STAFF"); // 新添加的VIP客戶不能選擇戶主、幕後老闆
            return _lst;
        }

        public static ReadOnlyCollection<Option> LoadCommonStatus(bool pEmptyOption) {
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("COMMON_STATUS", pEmptyOption, false));
        }

        public static ReadOnlyCollection<Option> LoadBirthdayReportType() {
            return new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "BirthdayPersonRpt", Title = Lang.txtBirthdayPersonRpt },
                new Option { Key = "BirthdayApprovalForMFMRpt", Title = $"{Lang.txtBirthdayApprovalRpt}（{Lang.txtMacau}）" },
                new Option { Key = "BirthdayRefundForMFMRpt", Title = $"{Lang.txtBirthdayRefundRpt}（{Lang.txtMacau}）" },
                new Option { Key = "BirthdayApprovalForMNLRpt", Title = $"{Lang.txtBirthdayApprovalRpt}（{Lang.txtManila}）" },
                new Option { Key = "BirthdayRefundForMNLRpt", Title = $"{Lang.txtBirthdayRefundRpt}（{Lang.txtManila}）" },
                new Option { Key = "BirthdayApprovalForMDRpt", Title = $"{Lang.txtBirthdayApprovalRpt}（{Lang.txtMDBirthdayRpt}）" },
                });
        }
    }
}
