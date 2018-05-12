using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public class TravelAgencyList {
        private static GetTravelAgencyListForShareResult[] __travelAgencyList = null;
        private static GetTravelAgencyList_ShareRp __travelAgencyRp = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearTravelAgencyList() {
            __travelAgencyList = null;
            __travelAgencyRp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetTravelAgencyList_ShareRp Get() {
            if (__travelAgencyRp == null) {
                var _rt = new GetTravelAgencyList_ShareRt() {
                    pStatus = ' ',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _repository = new ShareRepository();
                __travelAgencyRp = _repository.GetTravelAgencyList(_rt);
            }
            return __travelAgencyRp;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;
            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList;
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHotelTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;
            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsHotel == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsHotel == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetShowTicketTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsShowTic == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsShowTic == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetAirTicketTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsAirTic == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsAirTic == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetTourGuideTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;
            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsTourGuide == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsTourGuide == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetLeadingTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsLeading == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsLeading == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetPickupTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsPickup == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsPickup == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetFerryTicketTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsShip == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsShip == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }

            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHeliTicTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsHelicopter == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsHelicopter == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetPrivatePlaneTicTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsPrivatePlane == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsPrivatePlane == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetRestaurantTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsRestaurant == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsRestaurant == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }

            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetCheckInTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsCheckIn == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsCheckIn == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }

            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetVisaTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;

            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsVisa == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsVisa == 'Y')?.ToArray();
                }

                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetTravePacTravelAgencyLst(bool isIncludeTerminate = false) {
            if (__travelAgencyList?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    __travelAgencyList = _rp.wLst;
                } else {
                    __travelAgencyList = null;
                }
            }

            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetTravelAgencyListForShareResult[] _lst = null;
            if (__travelAgencyList?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __travelAgencyList?.Where(result => result.wIsTravelPac == 'Y' && result.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __travelAgencyList?.Where(result => result.wIsTravelPac == 'Y')?.ToArray();
                }
                _travelAgencyList.AddRange(_lst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString() }));
            }
            return _travelAgencyList;
        }
    }
}
