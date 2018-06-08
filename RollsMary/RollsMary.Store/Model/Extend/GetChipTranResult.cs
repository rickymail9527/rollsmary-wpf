using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Store.StoreService {
    public partial class GetChipTranResult {

        public bool wIsEnabledButton {
            get {
                //Online or Offline data
                return !LoginInfo.wIsOffline || wIsOffline == "Y";
            }
            set { }
        }

        public bool wIsEnabledWithDrawButton {
            get {
                bool _rtn = wStatus == 'O';

                if (SysInfo.mIIS == null || SysInfo.mIIS.Count() == 0) {
                    return _rtn;
                } else {
                    bool _isHQ = SysInfo.mIIS.Any(q => q.wMaster == 'Y' && q.wSlave == 'N' && q.wHQ == 'Y');
                    mIISModel _tmpCompIIS = SysInfo.mIIS.Where(q => q.wCompNo == wCompNo && q.wSlave == 'Y').FirstOrDefault(); //avoid company not in the list
                    bool _isCompOnline = _tmpCompIIS == null ? true : _tmpCompIIS.wIsOnline == 'Y';

                    return _rtn && ((!LoginInfo.wIsOffline && !_isHQ) || (!_isHQ && wCompNo == LoginInfo.wCompNo) || (_isHQ && _isCompOnline));
                }
            }
            set { }
        }
    }
}
