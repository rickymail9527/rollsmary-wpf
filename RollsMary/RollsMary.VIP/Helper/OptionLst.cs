using RollsMary.Share.Global;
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
                    _lst.Add(new Option { Title = pShowCodeTitle ? (item.wCode + " - " + item.wTitle) : item.wTitle, Key = item.wCode, IsEnabled = item.wCanSelect == 'Y' });
            }

            return _lst;
        }

        public static ReadOnlyCollection<Option> LoadAuthIdentity(bool pEmptyOption = false) {
            // R#55422，OP#25148，[VIP生日系統] 隱藏舊身份
            var _lst = new List<Option>(RollsMary.Share.Global.OptionLst.AuthIdentityLst.Options.Where(item => item.Key != "ASSISTANT" && item.Key != "DIRECTOR" && item.Key != "MARKETNG"));

            _lst.Insert(0, new Option { Key = "RM_AGENT", Title = Lang.txtRM_AgentCode });

            if (pEmptyOption)
                _lst.Insert(0, new Option { Key = string.Empty, Title = string.Empty });

            return new ReadOnlyCollection<Option>(_lst);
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
                new Option { Key = "NA", Title = Lang.txtNotApproved, wDescr = "#FFD0021B" },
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
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("VIP_PERSON_IDENTITY", pEmptyOption, false));
        }

        public static ReadOnlyCollection<Option> LoadCommonStatus(bool pEmptyOption) {
            return new ReadOnlyCollection<Option>(OptionLst.GetCRMLookup("COMMON_STATUS", pEmptyOption, false));
        }

        public static ReadOnlyCollection<Option> LoadBirthdayReportType() {
            return new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "BirthdayMDPersonRpt", Title = $"{Lang.txtBirthdayPersonRpt}（MD）" },
                new Option { Key = "BirthdayVIPPersonRpt", Title = $"{Lang.txtBirthdayPersonRpt}（VIP）" },
                new Option { Key = "BirthdayApprovalForMFMRpt", Title = $"{Lang.txtBirthdayApprovalRpt}（{Lang.txtMacau}）" },
                new Option { Key = "BirthdayRefundForMFMRpt", Title = $"{Lang.txtBirthdayRefundRpt}（{Lang.txtMacau}）" },
                new Option { Key = "BirthdayApprovalForMNLRpt", Title = $"{Lang.txtBirthdayApprovalRpt}（{Lang.txtManila}）" },
                new Option { Key = "BirthdayRefundForMNLRpt", Title = $"{Lang.txtBirthdayRefundRpt}（{Lang.txtManila}）" },
                new Option { Key = "BirthdayApprovalForMDRpt", Title = $"{Lang.txtBirthdayApprovalRpt}（{Lang.txtMDBirthdayRpt}）" },
            });
        }
    }
}
