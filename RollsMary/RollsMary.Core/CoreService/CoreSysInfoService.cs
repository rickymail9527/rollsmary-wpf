using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Core.ViewModel {

    public class CoreSysInfoService {
        private ICoreRepository __repository = new CoreRepository();
        public void GetLookup() {
            SysInfo.mLookup = SysInfo.mLookup.Where(c => (c.wUserLineGrp ?? string.Empty) == string.Empty).ToList();
        }

        public void GetLookUpLineGrp() {
            SysInfo.mLookupLineGrp = SysInfo.mLookupLineGrp.Where(c => (c.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp).ToList();
        }


        public async void GetCompShift_ByCompNo() {
            GetCompShift_ByCompNoRp _u = await __repository.GetCompShift_ByCompNo(LoginInfo.wCompNo, LoginInfo.wCageCodeIn);

            List<Share.Models.CompShiftModel> _convertList = new List<Share.Models.CompShiftModel>();

            _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.CompShiftModel>()));
            SysInfo.CompShift = _convertList;

            LoginInfo.wInputShift = _u.wLst.FirstOrDefault().wShift.ToString() ?? "1";
            LoginInfo.wInputDate = _u.wLst.FirstOrDefault().wDate;
        }

        public void GetCompany_UserControl() {
            //GetCompany_UserControlRp _u = await __repository.GetCompany_UserControl();

            List<Share.Models.UcCompanyModel> _convertList = new List<Share.Models.UcCompanyModel>();

            _convertList.Add(new Share.Models.UcCompanyModel() { wCompNo = 0, wCName = Lang.typeCompAll, wLocation = "ALL", wSortSeq = 0 });
            SysInfo.UcCompany.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.UcCompanyModel>()));
            //_u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.UcCompany>()));
            SysInfo.UcCompany = _convertList;
        }

        public async void GetLevelSet_UserControl() {
            GetLevelSetLstRt _rt = new GetLevelSetLstRt();
            _rt.wAgentLevel = null;
            GetLevelSetLstRp _u = await __repository.GetLevelSet(_rt);

            List<Share.Models.mLevelSetModel> _convertList = new List<Share.Models.mLevelSetModel>();

            if (_u.mLst != null)
                _u.mLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.mLevelSetModel>()));

            SysInfo.mLevelSet = _convertList;
        }

        public async void GetCountry() {
            GetCountryListRp _u = await __repository.GetCountryList();

            List<Share.Models.vwCountryModel> _convertList = new List<Share.Models.vwCountryModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.vwCountryModel>()));

            SysInfo.vwCountry = _convertList;
        }

        public async void GetCountryCode() {
            GetCountryCodeRp _u = await __repository.GetCountryCode();
            List<Share.Models.CountryCodeModel> _convertList = new List<Share.Models.CountryCodeModel>();
            if (_u.wLst != null) {
                _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.CountryCodeModel>()));
            }
            SysInfo.CountryCode = _convertList;
        }

        public async void GetLineGrpUsr() {
            GetUserRp _u = await __repository.GetUser(new GetUserRt { pLineGrp = LoginInfo.wLineGrp, pUsrID = string.Empty });
            List<Option> list = new List<Option>();
            if (_u.wLst != null) {
                _u.wLst.ToList().ForEach(e => list.Add(new Option { Key = e.RowID.ToString(), Title = e.wCName }));
            }
            SysInfo.LineGrpUsr = list;
        }

        public async void GetRoleList_ByCompNo() {
            GetRoleList_ByCompNoRt _rt = new GetRoleList_ByCompNoRt();
            _rt.pCompNo = LoginInfo.wCompNo;
            _rt.pLineGrp = LoginInfo.wLineGrp;
            _rt.bCageCodeIn = LoginInfo.wCageCodeIn;
            GetRoleList_ByCompNoRp _u = await __repository.GetRoleList_ByCompNo(_rt);

            List<Share.Models.mRoleModel> _convertList = new List<Share.Models.mRoleModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.mRoleModel>()));

            SysInfo.mRole = _convertList;
        }

        public async void GetTranLogTable() {
            GetTranLogTableRp _u = await __repository.GetTranLogTableList();

            List<Share.Models.mTranLogModel> _convertList = new List<Share.Models.mTranLogModel>();

            _convertList.Add(new Share.Models.mTranLogModel() { wCName = "", wDataCode = "" });
            if (_u.wLst != null) {
                _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.mTranLogModel>()));
                SysInfo.TranLogTable = _convertList;
            }
        }

        public async void GetSysTableType() {
            GetSysTableTypeRp _u = await __repository.GetSysTableType();
            List<Share.Models.SysTableTypeModel> _convertList = new List<Share.Models.SysTableTypeModel>();
            if (_u.wSysTableLst != null) {
                _u.wSysTableLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.SysTableTypeModel>()));
            }
            SysInfo.mSysTableType = _convertList;
        }

        public async void GetRollCombo(int pCompNo) {
            GetRollComboRp _u = await __repository.GetRollCombo(new GetRollComboRt() { pCompNo = pCompNo });

            List<RollComboModel> _converList = new List<RollComboModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<RollComboModel>()));

            SysInfo.RollCombo = _converList;
        }

        public async void GetAllRollCombo() {
            GetALLRollComboRp _u = await __repository.GetALLRollCombo();

            List<mRollComboModel> _converList = new List<mRollComboModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<mRollComboModel>()));

            SysInfo.RollComboAll = _converList;
        }


        public async void GetAddressList() {
            GetAddressListRp _rp = new GetAddressListRp();
            _rp = __repository.GetAddressList(new GetAddressListRt() {
                pLevel = 4,
                pCountryCode = string.Empty,
                pRefCode = string.Empty
            });

            List<Share.Models.mCountryDtlModel> _converList = new List<Share.Models.mCountryDtlModel>();
            if (_rp.wLst != null)
                _rp.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<Share.Models.mCountryDtlModel>()));

            SysInfo.CountryDtlModel = _converList;
        }
    }
}