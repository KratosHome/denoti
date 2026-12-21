package app.denoti.journal

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import java.util.concurrent.Future

class UsageJob : JobService() {
    private var work: Future<*>? = null

    override fun onStartJob(params: JobParameters): Boolean {
        val context = applicationContext
        work = UsageChannel.worker.submit {
            try {
                UsageStore(context).use { store ->
                    if (UsageChannel.allowed(context)) store.refresh() else store.revoke()
                }
            } finally {
                if (!Thread.currentThread().isInterrupted) jobFinished(params, false)
            }
        }
        return true
    }

    override fun onStopJob(params: JobParameters): Boolean {
        work?.cancel(true)
        return false
    }

    companion object {
        private const val JOB = 2610
        const val NORMAL_INTERVAL = 6 * 3_600_000L

        fun schedule(context: Context, alerts: Boolean): Boolean = runCatching {
            val scheduler = checkNotNull(context.getSystemService(JobScheduler::class.java))
            val interval = if (alerts) 15 * 60_000L else NORMAL_INTERVAL
            if (scheduler.getPendingJob(JOB)?.intervalMillis == interval) return true
            val job = JobInfo.Builder(JOB, ComponentName(context, UsageJob::class.java))
                .setPeriodic(interval)
                .setPersisted(true)
                .build()
            scheduler.schedule(job) == JobScheduler.RESULT_SUCCESS
        }.getOrDefault(false)

        fun cancel(context: Context) {
            context.getSystemService(JobScheduler::class.java)?.cancel(JOB)
        }
    }
}
