using FaceProcess.Share.Models;
using FaceProcess.Utils.Models;
using Microsoft.ProjectOxford.Face;
using Microsoft.ProjectOxford.Face.Contract;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace FaceProcess.Utils {

    public class FaceCore : IDisposable {
        private bool __disposed = false;

        ~FaceCore() { // finalizer
            Dispose();
        }

        public void Dispose() {
            // This object will be cleaned up by the Dispose method.
            // Therefore, you should call GC.SupressFinalize to
            // take this object off the finalization queue
            // and prevent finalization code for this object
            // from executing a second time.
            if (__disposed)
                return;

            __disposed = true;

            GC.SuppressFinalize(this);
        }

        public BaseResultModel Initialize(string PersonGroupID, string pSubscriptionKey) {
            BaseResultModel _rtn = new BaseResultModel();
            var sw = Stopwatch.StartNew();

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    PersonGroup[] _pgArr = Task.Run(() => _faceServiceClient.ListPersonGroupsAsync()).Result;
                    _faceServiceClient.CreatePersonGroupAsync(PersonGroupID.ToLower(), PersonGroupID.ToUpper());
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public DetectFacesFromImageResultModel DetectFacesFromImage(MemoryStream pFileStream, int pMaxImageSize, int pImageWidth, int pImageHeight, string pSubscriptionKey) {
            DetectFacesFromImageResultModel _rtn = new DetectFacesFromImageResultModel();
            List<FaceModel> _rtnList = new List<FaceModel>();
            var sw = Stopwatch.StartNew();

            try {
                Image _oriImage = null;
                Microsoft.ProjectOxford.Face.Contract.Face[] _faces = null;

                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    using (MemoryStream _m = new MemoryStream()) {
                        pFileStream.CopyTo(_m);
                        _m.Position = 0;
                        _faces = Task.Run(() => _faceServiceClient.DetectAsync(_m, true, true, new FaceAttributeType[] { FaceAttributeType.Gender, FaceAttributeType.Age, FaceAttributeType.FacialHair, FaceAttributeType.Smile })).Result;
                        _oriImage = Image.FromStream(pFileStream);
                    }
                }

                if (_oriImage != null && _faces != null) {
                    foreach (var face in _faces) {
                        int _x = face.FaceRectangle.Left - (face.FaceRectangle.Width / 2) > 0 ? face.FaceRectangle.Left - (face.FaceRectangle.Width / 2) : 0;
                        int _y = face.FaceRectangle.Top - (face.FaceRectangle.Height / 2) > 0 ? face.FaceRectangle.Top - (face.FaceRectangle.Height / 2) : 0;
                        int _width = _x + face.FaceRectangle.Width * 2 < pImageWidth ? face.FaceRectangle.Width * 2 : pImageWidth - _x;
                        int _height = _y + face.FaceRectangle.Height * 2 < pImageHeight ? face.FaceRectangle.Height * 2 : pImageHeight - _y;

                        Rectangle _rect = new Rectangle() { X = _x, Y = _y, Width = _width, Height = _height };

                        _rtnList.Add(new FaceModel() {
                            ImageArray = CropImage(_oriImage, _rect),
                            Left = face.FaceRectangle.Left,
                            Top = face.FaceRectangle.Top,
                            Width = face.FaceRectangle.Width,
                            Height = face.FaceRectangle.Height,
                            FaceId = face.FaceId.ToString(),
                            Gender = face.FaceAttributes.Gender,
                            Age = string.Format("{0:#} years old", face.FaceAttributes.Age),
                            FacialHair = string.Format(
                                "Moustache: {0}, Beard: {1}, Sideburn: {2}",
                                face.FaceAttributes.FacialHair == null ? "None" : face.FaceAttributes.FacialHair.Moustache.ToString(),
                                face.FaceAttributes.FacialHair == null ? "None" : face.FaceAttributes.FacialHair.Beard.ToString(),
                                face.FaceAttributes.FacialHair == null ? "None" : face.FaceAttributes.FacialHair.Sideburns.ToString()),
                            IsSmiling = face.FaceAttributes.Smile > 0.0 ? "Smile" : "Not Smile",
                        });
                    }

                    _rtn.FaceList = _rtnList;
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public CreatePersonResultModel CreatePerson(string pGroupID, string pPersonName, byte[] pImageArray, string pSubscriptionKey) {
            CreatePersonResultModel _rtn = new CreatePersonResultModel() { code = "0", msg = "" };

            try {
                CreatePersonResult _createPersonResult = new CreatePersonResult();

                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    _createPersonResult = Task.Run(() => _faceServiceClient.CreatePersonAsync(pGroupID, pPersonName)).Result;

                    if (_createPersonResult != null && _createPersonResult.PersonId != null) {
                        //List<Task> _tasks = new List<Task>();
                        _rtn.photo_guid_list = new List<string>();

                        // foreach (Image _i in pImage) {
                        using (MemoryStream _m = new MemoryStream(pImageArray)) {
                            _m.Position = 0;

                            AddPersistedFaceResult _addResult = Task.Run(() => _faceServiceClient.AddPersonFaceAsync(pGroupID, _createPersonResult.PersonId, _m)).Result;

                            if (_addResult != null) {
                                _rtn.photo_guid_list.Add(_addResult.PersistedFaceId.ToString());
                            }
                        }
                        //}

                        //Task.WhenAll(_tasks);

                        _rtn.group_guid = _createPersonResult.PersonId.ToString();
                    }
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public AddFaceToPersonResultModel AddFaceToPerson(string pGroupID, string pPersonID, byte[] pImageArray, string pSubscriptionKey) {
            AddFaceToPersonResultModel _rtn = new AddFaceToPersonResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    using (MemoryStream _m = new MemoryStream(pImageArray)) {
                        _m.Position = 0;

                        AddPersistedFaceResult _result = Task.Run(() => _faceServiceClient.AddPersonFaceAsync(pGroupID, new Guid(pPersonID), _m)).Result;
                        if (_result != null)
                            _rtn.photo_guid = _result.PersistedFaceId.ToString();
                    }
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public BaseResultModel DeleteFaceFromPerson(string pPersonGroupID, string pPersonID, string pPersistedFaceId, string pSubscriptionKey) {
            return Task.Run(() => DeleteFaceFromPersonAsync(pPersonGroupID, pPersonID, pPersistedFaceId, pSubscriptionKey)).Result;
        }

        public async Task<BaseResultModel> DeleteFaceFromPersonAsync(string pPersonGroupID, string pPersonID, string pPersistedFaceId, string pSubscriptionKey) {
            BaseResultModel _rtn = new BaseResultModel();
            var sw = Stopwatch.StartNew();

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    await Task.Run(() => _faceServiceClient.DeletePersonFaceAsync(pPersonGroupID, new Guid(pPersonID), new Guid(pPersistedFaceId)));
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public BaseResultModel TrainPersonGroup(string pPersonGroupID, string pSubscriptionKey) {
            return Task.Run(() => TrainPersonGroupAsync(pPersonGroupID, pSubscriptionKey)).Result;
        }

        public async Task<BaseResultModel> TrainPersonGroupAsync(string pPersonGroupID, string pSubscriptionKey) {
            BaseResultModel _rtn = new BaseResultModel();
            var sw = Stopwatch.StartNew();

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    await _faceServiceClient.TrainPersonGroupAsync(pPersonGroupID);
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public IdentifyFaceResultModel Identify(string pPersonGroupID, string face_guid, string pSubscriptionKey) {
            IdentifyFaceResultModel _rtn = new IdentifyFaceResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    List<Guid> _guidList = new List<Guid>();
                    _guidList.Add(new Guid(face_guid));
                    IdentifyResult[] _rsltArr = Task.Run(() => _faceServiceClient.IdentifyAsync(pPersonGroupID, _guidList.ToArray(), 5)).Result;
                    _rtn.person_list = new List<PersonIdentity>();

                    if (_rsltArr != null && _rsltArr.Count() > 0) {
                        foreach (Candidate _c in _rsltArr.FirstOrDefault().Candidates) {
                            Person _p = Task.Run(() => _faceServiceClient.GetPersonAsync(pPersonGroupID, _c.PersonId)).Result;

                            if (_p != null)
                                _rtn.person_list.Add(new PersonIdentity() { person_guid = _c.PersonId.ToString(), name = _p.Name ?? "" });
                            //_rsltArr.Select(s => s.Candidates.Select(c => c.PersonId.ToString()).FirstOrDefault()).ToList();
                        }
                    }
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public GetAllPersonsResultModel GetPersonsFromPersonGroup(string pPersonGroupID, string pSubscriptionKey) {
            GetAllPersonsResultModel _rtn = new GetAllPersonsResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    Person[] _pArr = Task.Run(() => _faceServiceClient.GetPersonsAsync(pPersonGroupID)).Result;

                    if (_pArr != null) {
                        _rtn.person_list = _pArr.ToList().Select(s => new PersonIdentity() { person_guid = s.PersonId.ToString(), name = s.Name, photo_cnt = s.PersistedFaceIds.Count() }).ToList();
                    }
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public GetAllPersonGroupsResultModel GetPersonGroups(string pSubscriptionKey) {
            GetAllPersonGroupsResultModel _rtn = new GetAllPersonGroupsResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    PersonGroup[] _pArr = Task.Run(() => _faceServiceClient.ListPersonGroupsAsync()).Result;

                    if (_pArr != null) {
                        _rtn.person_group_list = _pArr.ToList().Select(s => s.PersonGroupId).ToList();
                    }
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public BaseResultModel CreatePersonGroup(string pPersonGroupID, string pPersonGroupName, string pPersonGroupUserData, string pSubscriptionKey) {
            return Task.Run(() => CreatePersonGroupAsync(pPersonGroupID, pPersonGroupName, pPersonGroupUserData, pSubscriptionKey)).Result;
        }

        public async Task<BaseResultModel> CreatePersonGroupAsync(string pPersonGroupID, string pPersonGroupName, string pPersonGroupUserData, string pSubscriptionKey) {
            DeletePersonResultModel _rtn = new DeletePersonResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    await Task.Run(() => _faceServiceClient.CreatePersonGroupAsync(pPersonGroupID, pPersonGroupName, pPersonGroupUserData));
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public GetPersonPhotosResultModel GetPersonPhotos(string pPersonGroupID, string pPersonGuid, string pSubscriptionKey) {
            GetPersonPhotosResultModel _rtn = new GetPersonPhotosResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    Person _p = Task.Run(() => _faceServiceClient.GetPersonAsync(pPersonGroupID, new Guid(pPersonGuid))).Result;

                    if (_p != null) {
                        _rtn.photo_guid_list = _p.PersistedFaceIds.ToList().Select(s => s.ToString()).ToList();
                        //foreach (Guid _g in _p.PersistedFaceIds) {
                        //    Task.Run(() => _faceServiceClient.Get("yta", new Guid(pPersonGuid))).Result;
                        //    _rtn.photo_list = //_p.ToList().Select(s => new PersonIdentity() { person_guid = s.PersonId.ToString(), name = s.Name, photo_cnt = s.PersistedFaceIds.Count() }).ToList();
                        //}
                    }
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        public DeletePersonResultModel DeletePerson(string pPersonGroupID, string pGuid, string pSubscriptionKey) {
            return Task.Run(() => DeletePersonAsync(pPersonGroupID, pGuid, pSubscriptionKey)).Result;
        }

        public async Task<DeletePersonResultModel> DeletePersonAsync(string pPersonGroupID, string pGuid, string pSubscriptionKey) {
            DeletePersonResultModel _rtn = new DeletePersonResultModel() { code = "0", msg = "" };

            try {
                using (var _faceServiceClient = new FaceServiceClient(pSubscriptionKey)) {
                    await _faceServiceClient.DeletePersonAsync(pPersonGroupID, new Guid(pGuid));
                }
            } catch (Exception ex) {
                var _oriEx = ex.GetBaseException();

                if (_oriEx is FaceAPIException) {
                    _rtn.code = (_oriEx as FaceAPIException).ErrorCode;
                    _rtn.msg = (_oriEx as FaceAPIException).ErrorMessage;
                } else {
                    _rtn.code = "50002";
                    _rtn.msg = ex.Message;
                }
            }

            return _rtn;
        }

        private static byte[] CropImage(Image pImg, Rectangle pCropArea) {
            Bitmap _bmpImage = new Bitmap(pImg);
            Bitmap _croppedImage = _bmpImage.Clone(pCropArea, _bmpImage.PixelFormat);

            using (var ms = new MemoryStream()) {
                _croppedImage.Save(ms, ImageFormat.Bmp);
                return ms.ToArray();
            }
        }
    }
}