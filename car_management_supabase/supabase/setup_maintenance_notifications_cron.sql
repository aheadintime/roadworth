select cron.unschedule(jobid)
  from cron.job
  where jobname = 'dispatch-maintenance-notifications-hourly';

select cron.schedule(
  'dispatch-maintenance-notifications-hourly',
  '0 * * * *',
  $job$
    select net.http_post(
      url := (
        select decrypted_secret
        from vault.decrypted_secrets
        where name = 'supabase_project_url'
      ) || '/functions/v1/dispatch-maintenance-notifications',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || (
          select decrypted_secret
          from vault.decrypted_secrets
          where name = 'supabase_service_role_key'
        )
      ),
      body := '{}'::jsonb,
      timeout_milliseconds := 60000
    );
  $job$
);
