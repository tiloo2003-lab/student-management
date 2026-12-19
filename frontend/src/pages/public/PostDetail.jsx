import { categoryLabel } from '../../categoryLabel';
import LoadError from '../../components/LoadError';
import { useUnsavedChanges } from '../../useUnsavedChanges';
import { useState } from 'react';
import useResource from '../../useResource';
import { Link, useParams } from 'react-router-dom';
import api, { errMsg } from '../../api';
import { useAuth } from '../../useAuth';
import { confirmDelete, notify } from '../../notify';
import PostCard, { RankList } from './PostCard';
import { fmtDate } from '../../utils';
import { fmtNumber, readMinutes, timeAgo, useLikes } from './likes';
import { usePageTitle } from '../../components/usePageTitle';

export default function PostDetail() {
  const { id } = useParams();
  return <Article key={id} id={id} />;
}

function Article({ id }) {
  const { user } = useAuth();
  const { liked, toggle } = useLikes();
  const { data: post, setData: setPost, status, error, retry } = useResource(`/posts/${id}`);
  const popular = useResource('/posts?sort=views&per_page=6');
  const discussion = useResource(`/posts/${id}/comments`);
  const comments = discussion.data ?? [];
  const setComments = discussion.setData;
  const [content, setContent] = useState('');
  const [sending, setSending] = useState(false);
  const [copied, setCopied] = useState(false);
  useUnsavedChanges(content.trim().length > 0);
  usePageTitle(status === 404 ? 'Post not found' : post?.title || 'Loading post');

  if (status === 404) return <main className="pub-main"><div className="pub-empty">Post not found. <Link to="/news">Browse news</Link></div></main>;
  if (error) return <main className="pub-main"><LoadError message={error} onRetry={retry} /></main>;
  if (!post) return <main className="pub-main"><div className="pub-empty">Loading...</div></main>;

  const isLiked = liked.includes(post.id);
  const url = window.location.href;
  const loginUrl = '/login';

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(url);
      setCopied(true);
      notify('Link copied. The recipient needs to sign in to read this post.');
      setTimeout(() => setCopied(false), 1800);
    } catch {
      notify('Could not copy the link', 'bad');
    }
  };

  const send = async (e) => {
    e.preventDefault();
    setSending(true);
    try {
      const { data } = await api.post(`/posts/${post.id}/comments`, { content });
      setComments((c) => [data, ...c]);
      setContent('');
      notify('Comment posted');
    } catch (err) {
      notify(errMsg(err), 'bad');
    } finally {
      setSending(false);
    }
  };

  const remove = async (comment) => {
    if (!(await confirmDelete('Your comment will be deleted.'))) return;
    try {
      await api.delete(`/posts/${post.id}/comments/${comment.id}`);
      setComments((c) => c.filter((x) => x.id !== comment.id));
      notify('Comment deleted');
    } catch (err) {
      notify(errMsg(err), 'bad');
    }
  };

  const canDelete = (c) => user && (user.role === 'admin' || c.user_id === user.id);

  return (
    <main className="pub-main">
      <div className="crumbs">
        <Link to="/">Home</Link><span>›</span>
        {post.category && <><Link to={`/category/${post.category.slug}`}>{categoryLabel(post.category)}</Link><span>›</span></>}
        <b>{post.title}</b>
      </div>

      <div className="list-layout">
        <article className="post-detail">
          {post.category && <Link to={`/category/${post.category.slug}`} className="chip">{categoryLabel(post.category)}</Link>}
          <h1>{post.title}</h1>
          <div className="meta">
            <span>Posted by: <b>{post.author?.name}</b></span>
            <span>{fmtDate(post.created_at)}</span>
            <span>👁 {fmtNumber(post.views_count)} views</span>
            <span>⏱ {readMinutes(post.content)} min read</span>
          </div>
          {post.image_url && <img className="cover" src={post.image_url} alt={post.title} />}
          <p className="lead">{post.description}</p>
          {post.content && <div className="body">{post.content}</div>}

          <div className="like-bar">
            <button className={`pub-btn ${isLiked ? 'liked' : ''}`}
              onClick={async () => { const c = await toggle(post.id); if (c === null) return; setPost((p) => ({ ...p, likes_count: c })); }}>
              {isLiked ? '♥ Liked' : '♡ Like this post'}
            </button>
            <span className="likes">{fmtNumber(post.likes_count)} likes</span>
            <div className="share">
              <button className="pub-btn" onClick={copy}>{copied ? 'Copied' : 'Copy link'}</button>
            </div>
          </div>

          <section className="comments">
            <h3 className="sec-title"><span>{discussion.data ? `Comments (${comments.length})` : 'Comments'}</span></h3>

            {user ? (
              <form onSubmit={send} className="cmt-form">
                <div className="cmt-as">Commenting as <b>{user.name}</b></div>
                <textarea rows={3} disabled={sending} aria-label="Comment" placeholder="Write a comment..." value={content} maxLength={1000} required onChange={(e) => setContent(e.target.value)} />
                <button className="pub-btn solid" disabled={sending || !discussion.data || !content.trim()}>{sending ? 'Sending...' : 'Post comment'}</button>
              </form>
            ) : (
              <div className="cmt-login">
                You need to <Link to={loginUrl}>sign in</Link> to join the discussion.
              </div>
            )}

            {discussion.error && <div role="alert">Comments could not be loaded. <button className="btn sm" onClick={discussion.retry}>Try again</button></div>}
            {discussion.loading && <div className="sub-muted" role="status">Loading comments…</div>}
            {discussion.data && comments.length === 0 && <div className="sub-muted">No comments yet.</div>}
            {comments.map((c) => (
              <div className="cmt" key={c.id}>
                <span className="cmt-ava">{c.name.trim()[0]?.toUpperCase()}</span>
                <div className="cmt-main">
                  <b>{c.name}</b> <small>{timeAgo(c.created_at)}</small>
                  <p>{c.content}</p>
                </div>
                {canDelete(c) && <button className="cmt-del" onClick={() => remove(c)}>Delete</button>}
              </div>
            ))}
          </section>

          {post.related?.length > 0 && (
            <section className="cat-section">
              <h3 className="sec-title"><span>Related posts</span></h3>
              <div className="grid-2">{post.related.map((p) => <PostCard key={p.id} post={p} />)}</div>
            </section>
          )}
        </article>

        <aside>
          {popular.error ? <LoadError message={popular.error} onRetry={popular.retry} />
            : <RankList title="Most read" posts={popular.data?.data ?? []} />}
        </aside>
      </div>
    </main>
  );
}
