package com.example.cyber_runner

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import ru.rustore.sdk.appupdate.manager.RuStoreAppUpdateManager
import ru.rustore.sdk.appupdate.manager.factory.RuStoreAppUpdateManagerFactory
import ru.rustore.sdk.appupdate.model.AppUpdateInfo
import ru.rustore.sdk.appupdate.model.AppUpdateOptions
import ru.rustore.sdk.appupdate.model.AppUpdateType
import ru.rustore.sdk.appupdate.model.UpdateAvailability
import ru.rustore.sdk.review.RuStoreReviewManagerFactory
import ru.rustore.sdk.review.model.ReviewInfo

class MainActivity : FlutterActivity() {
	private val channelName = "com.example.cyber_runner/rustore"

	private var cachedAppUpdateInfo: AppUpdateInfo? = null
	private var cachedReviewInfo: ReviewInfo? = null

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		val updateManager = RuStoreAppUpdateManagerFactory.create(this)
		val reviewManager = RuStoreReviewManagerFactory.create(this)

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"checkForUpdate" -> {
						updateManager.getAppUpdateInfo()
							.addOnSuccessListener { info ->
								cachedAppUpdateInfo = info
								result.success(
									info.updateAvailability == UpdateAvailability.UPDATE_AVAILABLE
								)
							}
							.addOnFailureListener { throwable ->
								result.error(
									"UPDATE_CHECK_FAILED",
									throwable.message,
									null
								)
							}
					}
					"startFlexibleUpdate" -> {
						val cachedInfo = cachedAppUpdateInfo
						if (cachedInfo == null) {
							updateManager.getAppUpdateInfo()
								.addOnSuccessListener { info ->
									cachedAppUpdateInfo = info
									startFlexibleUpdate(updateManager, info, result)
								}
								.addOnFailureListener { throwable ->
									result.error(
										"UPDATE_CHECK_FAILED",
										throwable.message,
										null
									)
								}
						} else {
							startFlexibleUpdate(updateManager, cachedInfo, result)
						}
					}
					"completeUpdate" -> {
						updateManager.completeUpdate(
							AppUpdateOptions.Builder()
								.appUpdateType(AppUpdateType.FLEXIBLE)
								.build()
						)
							.addOnSuccessListener {
								result.success(true)
							}
							.addOnFailureListener { throwable ->
								result.error(
									"UPDATE_COMPLETE_FAILED",
									throwable.message,
									null
								)
							}
					}
					"requestReview" -> {
						reviewManager.requestReviewFlow()
							.addOnSuccessListener { reviewInfo ->
								cachedReviewInfo = reviewInfo
								result.success(true)
							}
							.addOnFailureListener { throwable ->
								result.error(
									"REVIEW_REQUEST_FAILED",
									throwable.message,
									null
								)
							}
					}
					"launchReview" -> {
						val reviewInfo = cachedReviewInfo
						if (reviewInfo == null) {
							result.error("REVIEW_INFO_MISSING", "ReviewInfo not requested", null)
						} else {
							reviewManager.launchReviewFlow(reviewInfo)
								.addOnSuccessListener {
									result.success(true)
								}
								.addOnFailureListener { throwable ->
									result.error(
										"REVIEW_LAUNCH_FAILED",
										throwable.message,
										null
									)
								}
						}
					}
					else -> result.notImplemented()
				}
			}
	}

	private fun startFlexibleUpdate(
		updateManager: RuStoreAppUpdateManager,
		info: AppUpdateInfo,
		result: MethodChannel.Result,
	) {
		updateManager.startUpdateFlow(
			info,
			AppUpdateOptions.Builder()
				.appUpdateType(AppUpdateType.FLEXIBLE)
				.build()
		)
			.addOnSuccessListener { resultCode ->
				result.success(resultCode)
			}
			.addOnFailureListener { throwable ->
				result.error("UPDATE_START_FAILED", throwable.message, null)
			}
	}
}
