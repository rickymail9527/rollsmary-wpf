using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Xml.Linq;

namespace RollsMary.Web.Helpers {
    public class TransferCentreUtil {
        RollsMary.Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        public bool Set_Transfer(ref RollsMary.Web.Models.TransferCentreModel pTCM) {


            RollsMary.Data.RequestModels.Base.SetTransferCentreRt _rt = new RollsMary.Data.RequestModels.Base.SetTransferCentreRt();
            _rt.pTransferModel = pTCM.pTM;
            _rt.pTryRun = 'N'; // Try Run Need to PopUp and Confirm Again

            string _GUID = String.Empty;
            string _msg = String.Empty;
            XElement _wOfflineRIDMappingXML = null;
            int? _ErrCode = 0;
            List<RollsMary.Data.DataContext.BaseContext.SetTransferCentreResult> _list = _baseInfo.SetTransferCentre(_rt, ref _GUID, ref _ErrCode, ref _msg, ref _wOfflineRIDMappingXML);
            if (_ErrCode == 0) {

                pTCM.TransferCentreResult = new ObservableCollection<RollsMary.Data.DataContext.BaseContext.SetTransferCentreResult>(_list);
                //Real Run then SMS
                return true;
            } else {
                //Case ErrCode Not 0
                //ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msg);
                throw new Exception(Lang.global_msgFail + " " + _msg);
            }
        }
    }
}