-- Create a workspace using the authenticated user's identity.
-- This keeps table RLS enabled and does not expose a way to choose another owner.
create or replace function public.create_workspace(p_name text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_workspace public.workspaces%rowtype;
  v_name text := btrim(coalesce(p_name, ''));
begin
  if v_user_id is null then
    raise exception 'Bạn cần đăng nhập để tạo nhóm.';
  end if;

  if char_length(v_name) < 2 or char_length(v_name) > 80 then
    raise exception 'Tên nhóm phải có từ 2 đến 80 ký tự.';
  end if;

  insert into public.workspaces (name, owner_id)
  values (v_name, v_user_id)
  returning * into v_workspace;

  return jsonb_build_object(
    'id', v_workspace.id,
    'name', v_workspace.name,
    'invite_code', v_workspace.invite_code,
    'owner_id', v_workspace.owner_id
  );
end;
$$;

revoke all on function public.create_workspace(text) from public;
grant execute on function public.create_workspace(text) to authenticated;
