using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Place.ViewModel.UserControls {
    public class UcCaptialRollDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCaptialRollDtlViewModel>(TypeKey);
            /************************************************/
        }



        #region private properties
        private Service.IPlaceRepository __repository;

        //public RelayCommand ShowFilterCommand { get; private set; }


        #endregion

        public UcCaptialRollDtlViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;

            //ShowFilterCommand = new RelayCommand(ShowFilter);


        }


        #region getters and setters
        private string _wTranNo;
        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
                GetRollTranDtlByTranV2(_wTranNo);
            }
        }


        private List<GetRollTranDtlByTranV2Result> __GetRollTranDtlByTranV2Lst;
        public List<GetRollTranDtlByTranV2Result> GetRollTranDtlByTranV2Lst {
            get { return __GetRollTranDtlByTranV2Lst; }
            set {
                Set(() => GetRollTranDtlByTranV2Lst, ref __GetRollTranDtlByTranV2Lst, value);
            }
        }





        #endregion

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCCAPTIALROLLDTL;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn.bData != null) {
                wTranNo = ParamIn.bData as string;
            }

            base.Preload();
        }




        private async void GetRollTranDtlByTranV2(string pTranNo) {

            try {

                GetRollTranDtlByTranV2Rp _u = await __repository.GetRollTranDtlByTranV2(
                    new GetRollTranDtlByTranV2Rt {
                        pTranNo = pTranNo
                    });

                if (_u.msg == "OK") {
                    if (_u.wLst != null || _u.wRecordCount > 0) {


                        GetRollTranDtlByTranV2Lst = _u.wLst.ToList();

                    } else {

                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

    }
}
