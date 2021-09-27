using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Master.ViewModel {
    public class EditableLookUpItemDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EditableLookUpItemDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EDITABLELOOKUPITEMDTL;
            SetDtlTitleName(Lang.txtEditableLookUpItemLst);
            base.Set_ViewModel();
        }

        public override void Preload() {
            TypeLst = GetTypes();
            if (ParamIn != null && ParamIn.bRowID > 0) {
                LoadData();
            } else {
                EditableLookUpItemResult = new GetLookUpItemByRowIDResult() {
                    RecStatus = 'A',
                    RecDesc = string.Empty,
                    UserLineGrp = string.Empty,
                    ParentCode = string.Empty,
                    CanEdit = 'Y',
                    CanSelect = 'Y'
                };
            }
            base.Preload();
        }

        private ObservableCollection<GetEditableLookUpItemTypesResult> GetTypes() {
            var typeResult = _repository.GetEditableLookUpItemTypes();

            if ((typeResult?.wRecordCount ?? 0) > 0) {
                var typeLst = typeResult.wLst;
                var typeOptLst = new ObservableCollection<GetEditableLookUpItemTypesResult>();
                foreach (var item in typeLst) {
                    typeOptLst.Add(item);
                }
                typeOptLst.Insert(0, new GetEditableLookUpItemTypesResult { RecCode = string.Empty, Title = Lang.txtPleaseChoose });
                return typeOptLst;
            } else {
                return null;
            }
        }

        #region Getter/Setter
        private GetLookUpItemByRowIDResult _editableLookUpItemResult;
        public GetLookUpItemByRowIDResult EditableLookUpItemResult {
            get { return _editableLookUpItemResult; }
            set {
                Set(() => EditableLookUpItemResult, ref _editableLookUpItemResult, value);
                //_EditableLookUpItemResult.wUserLineGrp = LoginInfo.wLineGrp;
            }
        }

        private ObservableCollection<GetEditableLookUpItemTypesResult> _typeLst;
        public ObservableCollection<GetEditableLookUpItemTypesResult> TypeLst {
            get { return _typeLst; }
            set {
                Set(() => TypeLst, ref _typeLst, value);
            }
        }

        private string _selectedRecType;
        public string SelectedRecType {
            get { return _selectedRecType; }
            set {
                Set(() => SelectedRecType, ref _selectedRecType, value);
            }
        }
        #endregion
        #region Command
        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(EditableLookUpItemResult.RecType) || string.IsNullOrWhiteSpace(EditableLookUpItemResult.RecCode) || string.IsNullOrWhiteSpace(EditableLookUpItemResult.Title) || EditableLookUpItemResult.RecStatus == 0) {
                ShowMessage(DialogType.Caution, Lang.txtSUNERPLookUpItemMissingData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion
        #region Function
        private async void LoadData() {
            GetLookUpItemByRowIDRp _u = await _repository.GetLookUpItemByRowID(ParamIn.bRowID);
            if (_u.msg == "OK") {
                EditableLookUpItemResult = _u.wData;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + Environment.NewLine + _u.msg);
            }

        }

        private async void SaveData() {
            string _rtn = await _repository.SetLookUpItem(new List<GetLookUpItemByRowIDResult>() { EditableLookUpItemResult }, ParamIn.bActionType);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        #endregion

    }
}