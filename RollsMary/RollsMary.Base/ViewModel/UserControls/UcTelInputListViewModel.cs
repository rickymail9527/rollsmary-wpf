
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcTelInputListViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTelInputListViewModel>(TypeKey);
        }

        private Service.BaseRepository _repository = new Service.BaseRepository();
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCTELINPUT;
        }

        #region Binding

        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __inputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
        public DataList<GetUsrSMSTel_ByAgentCodeInResult> InputDataList { get { return __inputDataList; } set { Set(() => InputDataList, ref __inputDataList, value); } }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        #endregion Binding

        #region Command

        private RelayCommand<GetUsrSMSTel_ByAgentCodeInResult> __delCommand = null;

        public RelayCommand<GetUsrSMSTel_ByAgentCodeInResult> DelCommand {
            get {
                if (__delCommand == null) {
                    __delCommand = new RelayCommand<GetUsrSMSTel_ByAgentCodeInResult>((param) => this.OnDelCommand(param));
                }
                return __delCommand;
            }
        }

        #endregion Command

        #region Function

        public void AddData(GetUsrSMSTel_ByAgentCodeInResult item) {
            InputDataList.Add(item);
            RaisePropertyChanged("InputDataList");
        }

        private void OnDelCommand(GetUsrSMSTel_ByAgentCodeInResult item) {
            InputDataList.Remove(item);
            RaisePropertyChanged("InputDataList");
        }


        public async void LoadUsrSMSTel_ByAgentCodeIn(string pAgentCodeIn) {
            GetUsrSMSTel_ByAgentCodeInRp _rp = await _repository.GetUsrSMSTel_ByAgentCodeInAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                InputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("TEL_")).OrderBy(o => o.wSeq).ToList());
                //foreach (GetUsrSMSTel_ByAgentCodeInResult result in _rp.wLst.Where(w => w.wSMSGrp.StartsWith("TEL_")).OrderBy(o => o.wSeq).ToList())
                //    InputDataList.Add(new GetUsrSMSTel_ByAgentCodeInResult { wDialCode = result.wDialCode, wSeq = result.wSeq, wSMSGrp = result.wSMSGrp, wTel = result.wTel, wType = result.wType, wUserLineGrp = result.wUserLineGrp });
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        #endregion Function
    }
}