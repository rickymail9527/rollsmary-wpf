using FaceProcess.Share.Models;
using FaceProcess.Utils;
using FaceProcess.Utils.Models;
using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Results;

namespace FaceProcess.WebAPI.Controllers.V1 {

    public class MainController : BaseController {

        [ActionName("detect_face")]
        [HttpPost]
        public JsonResult<DetectFaceResultModel> ActionDetectFace([FromBody] DetectFaceModel model) {
            DetectFaceResultModel _rtn = new DetectFaceResultModel();

            if (!CheckIdentity()) {
                _rtn = new DetectFaceResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            List<FaceModel> _fmList = new List<FaceModel>();

            using (FaceCore _fc = new FaceCore()) {
                using (MemoryStream _m = new MemoryStream(model.image_byte_array)) {
                    try {
                        _fmList = _fc.DetectFacesFromImage(_m, model.max_image_size, model.image_width, model.image_height, SubscriptionKey).FaceList;
                    } catch (Exception _ex) {
                        _rtn.code = "500002";
                        _rtn.msg = _ex.Message;
                    }
                }
            }

            _rtn.face_list = _fmList;

            return Json(_rtn);
        }

        [ActionName("add_person")]
        [HttpPost]
        public JsonResult<AddPersonResultModel> ActionAddPerson([FromBody] AddPersonModel model) {
            AddPersonResultModel _rtn = new AddPersonResultModel();

            if (!CheckIdentity()) {
                _rtn = new AddPersonResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                //List<Image> _imgList = new List<Image>();
                //_imgList.Add(model.image);
                try {
                    try {
                        CreatePersonResultModel _createPersonResult = _fc.CreatePerson(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_name, model.image_byte_array, SubscriptionKey);

                        if (_createPersonResult.code == "PersonGroupNotFound") {
                            BaseResultModel _createPersonGroupResult = _fc.CreatePersonGroup(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat) + " Data", null, SubscriptionKey);

                            _createPersonResult = _fc.CreatePerson(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_name, model.image_byte_array, SubscriptionKey);
                        } else if (_createPersonResult.code == "QuotaExceeded") {
                            int _retryCnt = 0;

                            while (_createPersonResult.code == "QuotaExceeded" && _retryCnt < 10) {
                                if (!IncrementPersonGroupNumber()) {
                                    _retryCnt++;
                                    continue;
                                }

                                BaseResultModel _createPersonGroupResult = _fc.CreatePersonGroup(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat) + " Data", null, SubscriptionKey);
                                if (_createPersonGroupResult.code != "0") {
                                    _retryCnt++;
                                    continue;
                                }

                                _createPersonResult = _fc.CreatePerson(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_name, model.image_byte_array, SubscriptionKey);

                                _retryCnt++;
                            }
                        }

                        _fc.TrainPersonGroup(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), SubscriptionKey);

                        if (_createPersonResult != null)
                            _rtn.person_guid = _createPersonResult.group_guid;
                    } catch (Exception _ex) {
                        _rtn.code = "500002";
                        _rtn.msg = _ex.Message;
                    }
                } catch (Exception ex) {
                }
            }

            return Json(_rtn);
        }

        [ActionName("add_photo")]
        [HttpPost]
        public JsonResult<AddPhotoResultModel> ActionAddPhoto([FromBody] AddPhotoModel model) {
            AddPhotoResultModel _rtn = new AddPhotoResultModel();

            if (!CheckIdentity()) {
                _rtn = new AddPhotoResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                try {
                    AddFaceToPersonResultModel _createPersonResult = _fc.AddFaceToPerson(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_guid, model.image_byte_array, SubscriptionKey);
                    _fc.TrainPersonGroup(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), SubscriptionKey);

                    if (_createPersonResult != null)
                        _rtn.photo_guid = _createPersonResult.photo_guid;
                } catch (Exception _ex) {
                    _rtn.code = "500002";
                    _rtn.msg = _ex.Message;
                }
            }

            return Json(_rtn);
        }


        [ActionName("delete_photo")]
        [HttpPost]
        public JsonResult<BaseResultModel> ActionDeletePhoto([FromBody] DeletePhotoModel model) {
            BaseResultModel _rtn = new BaseResultModel();

            if (!CheckIdentity()) {
                _rtn = new BaseResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                try {
                    BaseResultModel _deletePersonResult = _fc.DeleteFaceFromPerson(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_guid, model.photo_guid, SubscriptionKey);
                    _fc.TrainPersonGroup(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), SubscriptionKey);

                    if (_deletePersonResult != null)
                        _rtn = _deletePersonResult;
                } catch (Exception _ex) {
                    _rtn.code = "500002";
                    _rtn.msg = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        [ActionName("identify_face")]
        [HttpPost]
        public JsonResult<IdentifyFaceResultModel> ActionIdentifyFace([FromBody] IdentifyFaceModel model) {
            IdentifyFaceResultModel _rtn = null;

            if (!CheckIdentity()) {
                _rtn = new IdentifyFaceResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                try {
                    int _currentPersonGroupNumber = 0;
                    List<int> _personGroupNumberList = new List<int>();

                    while (PersonGroupNumber >= _currentPersonGroupNumber && _rtn == null) {
                        for (int i = _currentPersonGroupNumber; i <= PersonGroupNumber && i <= MaxNumberOfConcurrentThread; i++) {
                            _personGroupNumberList.Add(i);
                        }

                        _currentPersonGroupNumber += MaxNumberOfConcurrentThread;

                        Parallel.ForEach(
                        _personGroupNumberList,
                        new ParallelOptions { MaxDegreeOfParallelism = MaxNumberOfConcurrentThread },
                        _personGroupNumber => {
                            IdentifyFaceResultModel _curRslt = _fc.Identify(PersonGroupBaseStr + "_" + _personGroupNumber.ToString(PersonGroupNumberStringFormat), model.photo_guid, SubscriptionKey);

                            if (_curRslt != null && _curRslt.code == "0" && _curRslt.person_list != null && _curRslt.person_list.Count > 0) {
                                _rtn = _curRslt;
                            }
                        }
                        );
                        bool BreakHere = true;
                    }
                } catch (Exception _ex) {
                    _rtn.code = "500002";
                    _rtn.msg = _ex.Message;
                }
            }

            return Json(_rtn ?? new IdentifyFaceResultModel());
        }

        [ActionName("list_all_group")]
        [HttpPost]
        public JsonResult<GetAllPersonsResultModel> ActionGetAllPersons([FromBody] GetAllPersonsModel model) {
            GetAllPersonsResultModel _rtn = new GetAllPersonsResultModel();

            if (!CheckIdentity()) {
                _rtn = new GetAllPersonsResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                _rtn = _fc.GetPersonsFromPersonGroup(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), SubscriptionKey);
            }

            return Json(_rtn);
        }


        [ActionName("list_all_scopes")]
        [HttpPost]
        public JsonResult<GetAllPersonGroupsResultModel> ActionGetAllScopes([FromBody] GetAllPersonGroupsModel model) {
            GetAllPersonGroupsResultModel _rtn = new GetAllPersonGroupsResultModel();

            if (!CheckIdentity()) {
                _rtn = new GetAllPersonGroupsResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                _rtn = _fc.GetPersonGroups(SubscriptionKey);
            }

            return Json(_rtn);
        }

        [ActionName("delete_group")]
        [HttpPost]
        public JsonResult<DeletePersonResultModel> ActionDeletePerson([FromBody] DeletePersonModel model) {
            DeletePersonResultModel _rtn = new DeletePersonResultModel();

            if (!CheckIdentity()) {
                _rtn = new DeletePersonResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                try {
                    _rtn = _fc.DeletePerson(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_guid, SubscriptionKey);
                } catch (Exception _ex) {
                    _rtn.code = "500002";
                    _rtn.msg = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        [ActionName("list_group_photos")]
        [HttpPost]
        public JsonResult<GetPersonPhotosResultModel> ActionGetPersonPhotos([FromBody] GetPersonPhotosModel model) {
            GetPersonPhotosResultModel _rtn = new GetPersonPhotosResultModel();

            if (!CheckIdentity()) {
                _rtn = new GetPersonPhotosResultModel() { code = "600001", msg = "Authenication failed" };
                return Json(_rtn);
            }

            using (FaceCore _fc = new FaceCore()) {
                try {
                    _rtn = _fc.GetPersonPhotos(PersonGroupBaseStr + "_" + PersonGroupNumber.ToString(PersonGroupNumberStringFormat), model.group_guid, SubscriptionKey);
                } catch (Exception _ex) {
                    _rtn.code = "500002";
                    _rtn.msg = _ex.Message;
                }
            }

            return Json(_rtn);
        }
    }
}