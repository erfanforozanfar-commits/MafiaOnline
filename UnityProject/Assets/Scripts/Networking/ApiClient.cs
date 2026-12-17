using System;
using System.Collections;
using System.Text;
using UnityEngine;
using UnityEngine.Networking;

namespace MafiaOnline.Networking
{
    public sealed class ApiClient : MonoBehaviour
    {
        public IEnumerator PostJson<TRequest, TResponse>(string route, TRequest payload,
            Action<TResponse> onSuccess, Action<string> onError, string bearerToken = null)
        {
            var url = ApiConfiguration.BaseUrl.TrimEnd('/') + "/" + route.TrimStart('/');
            var json = JsonUtility.ToJson(payload);
            using (var request = new UnityWebRequest(url, UnityWebRequest.kHttpVerbPOST))
            {
                request.uploadHandler = new UploadHandlerRaw(Encoding.UTF8.GetBytes(json));
                request.downloadHandler = new DownloadHandlerBuffer();
                request.timeout = ApiConfiguration.RequestTimeoutSeconds;
                request.SetRequestHeader("Content-Type", "application/json");
                if (!string.IsNullOrEmpty(bearerToken))
                    request.SetRequestHeader("Authorization", "Bearer " + bearerToken);

                yield return request.SendWebRequest();
                if (request.result != UnityWebRequest.Result.Success)
                {
                    onError?.Invoke("ارتباط با سرور ناموفق بود: " + request.error);
                    yield break;
                }

                try
                {
                    var response = JsonUtility.FromJson<TResponse>(request.downloadHandler.text);
                    onSuccess?.Invoke(response);
                }
                catch (Exception exception)
                {
                    onError?.Invoke("پاسخ سرور قابل خواندن نیست: " + exception.Message);
                }
            }
        }
    }
}