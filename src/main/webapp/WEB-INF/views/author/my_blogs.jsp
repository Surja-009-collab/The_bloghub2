<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Blog Repository — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; height:100vh; background:#f1f5f9; color:#1e293b;font-family:'Sora',sans-serif; }
        .main { flex:1; padding:40px 44px; overflow-y:auto; }
        /* SIDEBAR — identical to your original */
        .sidebar{ width:270px; background:linear-gradient(180deg,#f8fbff,#eef4ff); border-right:1px solid #e2e8f0; border-top-right-radius:24px; border-bottom-right-radius:24px; box-shadow:10px 0 35px rgba(37,99,235,0.08); display:flex; flex-direction:column; justify-content:space-between; padding:30px 22px; }
        .logo{ display:flex; align-items:center; gap:12px; font-family:'Merriweather', serif; font-weight:700; font-size:22px; color:#3b82f6; margin-bottom:40px; padding-bottom:20px; border-bottom:1px solid #e2e8f0; }
        .logo img{ width:36px; }
        .menu a{ display:flex; align-items:center; gap:12px; text-decoration:none; color:#475569; padding:12px 18px; border-radius:14px; margin-bottom:10px; transition:0.25s; font-weight:500; }
        .menu a img{ width:18px; }
        .menu a:hover{ background:#dbeafe; transform:translateX(4px); }
        .menu a.active{ background:#bfdbfe; color:#1e3a8a; font-weight:600; }
        .logout a, .Home a{ display:block; text-decoration:none; padding:12px; border-radius:14px; text-align:center; margin-top:10px; }
        .logout a{ color:#ef4444; background:#fff1f2; }
        .Home a{ color:#3b82f6; background:#eff6ff; }

        /* HEADER */
        .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:28px; }
        .header h1 { font-family:'Lora',serif; font-size:28px; color:#0f172a; }
        .header p { color:#64748b; margin-top:5px; font-size:14px; }
        .write-btn {
            background:#6366f1; color:white; padding:12px 22px; border-radius:12px;
            text-decoration:none; font-weight:700; font-size:14px;
            display:inline-flex; align-items:center; gap:8px;
            box-shadow:0 4px 15px rgba(99,102,241,0.3); transition:0.2s;
        }
        .write-btn:hover { background:#4f46e5; transform:translateY(-1px); }

        /* STATS */
        .stats-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:18px; margin-bottom:28px; }
        .stat-card { background:#fff; padding:20px; border-radius:16px; border:1px solid #e2e8f0; }
        .stat-card .label { font-size:11px; color:#64748b; text-transform:uppercase; letter-spacing:0.8px; font-weight:600; }
        .stat-card .value { font-size:28px; font-weight:700; margin-top:8px; }
        .v-total { color:#6366f1; } .v-pub { color:#22c55e; } .v-pend { color:#f59e0b; } .v-draft { color:#94a3b8; }

        /* TABS */
        .tab-bar { display:flex; gap:10px; margin-bottom:22px; flex-wrap:wrap; }
        .tab {
            padding:8px 20px; border-radius:30px; border:1px solid #e2e8f0;
            background:white; cursor:pointer; font-size:13px; font-weight:600;
            color:#64748b; transition:0.2s; font-family:'Sora',sans-serif;
        }
        .tab.active { background:#6366f1; color:white; border-color:#6366f1; }

        /* BLOG LIST */
        .blog-list { background:white; border-radius:20px; border:1px solid #e2e8f0; overflow:hidden; }

        .blog-row {
            display:flex; align-items:center; gap:16px;
            padding:18px 24px; border-bottom:1px solid #f1f5f9; transition:0.15s;
        }
        .blog-row:last-child { border-bottom:none; }
        .blog-row:hover { background:#f8fafc; }
        .blog-row.hidden { display:none; }

        .blog-thumb {
            width:72px; height:60px; border-radius:10px; object-fit:cover;
            background:#e2e8f0; flex-shrink:0;
        }
        .blog-thumb-placeholder {
            width:72px; height:60px; border-radius:10px; background:#f1f5f9;
            display:flex; align-items:center; justify-content:center;
            color:#94a3b8; font-size:20px; flex-shrink:0;
        }

        .blog-info { flex:1; min-width:0; }
        .blog-title-row { display:flex; align-items:center; gap:10px; margin-bottom:6px; flex-wrap:wrap; }
        .blog-title { font-size:15px; font-weight:700; color:#0f172a; }
        .blog-excerpt { font-size:13px; color:#64748b; margin-bottom:8px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:500px; }
        .blog-meta { display:flex; gap:16px; font-size:12px; color:#94a3b8; flex-wrap:wrap; }
        .meta-item { display:flex; align-items:center; gap:5px; }

        .badge { padding:3px 10px; border-radius:20px; font-size:11px; font-weight:700; text-transform:uppercase; }
        .badge-published { background:#dcfce7; color:#15803d; }
        .badge-pending   { background:#fef9c3; color:#854d0e; }
        .badge-draft     { background:#f1f5f9; color:#64748b; }
        .badge-rejected  { background:#fee2e2; color:#b91c1c; }

        .blog-actions { display:flex; gap:8px; flex-shrink:0; }
        .btn-act {
            padding:7px 14px; border-radius:9px; font-size:12px; font-weight:700;
            border:none; cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            display:inline-flex; align-items:center; gap:5px;
        }
        .btn-view   { background:#eff6ff; color:#2563eb; }
        .btn-view:hover   { background:#2563eb; color:white; }
        .btn-edit   { background:#eef2ff; color:#4f46e5; }
        .btn-edit:hover   { background:#4f46e5; color:white; }
        .btn-delete { background:#f1f5f9; color:#64748b; }
        .btn-delete:hover { background:#ef4444; color:white; }

        /* ── VIEW MODAL ── */
        .view-modal-overlay {
            display:none; position:fixed; inset:0;
            background:rgba(15,23,42,0.65); z-index:9999;
            align-items:center; justify-content:center; backdrop-filter:blur(5px);
        }
        .view-modal-overlay.open { display:flex; }
        .view-modal-box {
            background:white; border-radius:22px; padding:0;
            width:94%; max-width:820px; max-height:90vh; overflow-y:auto;
            position:relative; box-shadow:0 25px 60px rgba(0,0,0,0.2);
        }
        .view-modal-close {
            position:absolute; top:14px; right:16px; background:#f1f5f9;
            border:none; border-radius:8px; width:32px; height:32px;
            font-size:16px; cursor:pointer; color:#475569; z-index:10; transition:0.2s;
        }
        .view-modal-close:hover { background:#fee2e2; color:#b91c1c; }
        .view-modal-thumb { width:100%; max-height:300px; object-fit:cover; border-radius:22px 22px 0 0; display:block; }
        .view-modal-body { padding:28px 32px 32px; }
        .view-modal-title { font-size:22px; font-weight:700; color:#0f172a; margin-bottom:10px; line-height:1.3; font-family:'Lora',serif; }
        .view-modal-meta { font-size:13px; color:#64748b; display:flex; gap:16px; flex-wrap:wrap; margin-bottom:18px; }
        .view-modal-content {
            font-size:15px; line-height:1.9; color:#374151;
            border-top:1px solid #f1f5f9; padding-top:18px; margin-bottom:20px;
        }
        .view-modal-content h1,
        .view-modal-content h2,
        .view-modal-content h3 { color:#0f172a; margin:16px 0 8px; }
        .view-modal-content p { margin-bottom:12px; }
        .view-modal-content ul, .view-modal-content ol { margin:10px 0 10px 20px; }
        .view-modal-content strong { font-weight:700; }
        .view-modal-section { margin-top:24px; }
        .view-modal-section-title {
            font-size:14px; font-weight:700; color:#1e293b; margin-bottom:12px;
            text-transform:uppercase; letter-spacing:0.5px;
            display:flex; align-items:center; gap:8px;
        }
        .view-modal-video iframe, .view-modal-video video {
            width:100%; border-radius:12px; max-height:340px;
        }
        .view-modal-gallery { display:grid; grid-template-columns:repeat(3,1fr); gap:10px; }
        .view-modal-gallery img {
            width:100%; height:120px; object-fit:cover; border-radius:10px;
            border:1px solid #e2e8f0; cursor:pointer; transition:0.2s;
        }
        .view-modal-gallery img:hover { transform:scale(1.03); }

        .empty { text-align:center; padding:70px 20px; color:#94a3b8; }
        .empty i { font-size:48px; display:block; margin-bottom:16px; color:#e2e8f0; }

        /* WRITE BLOG MODAL */
        .modal-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.6); backdrop-filter:blur(8px); z-index:9999; align-items:center; justify-content:center; }
        .modal-overlay.open { display:flex; }
        .modal-box { background:white; border-radius:24px; width:90%; max-width:900px; max-height:92vh; overflow-y:auto; }
        .modal-header { display:flex; justify-content:space-between; align-items:center; padding:24px 28px; border-bottom:1px solid #f1f5f9; }
        .modal-header h2 { font-family:'Lora',serif; font-size:22px; color:#0f172a; }
        .modal-body { padding:28px; }
        .modal-close { background:none; border:none; font-size:20px; cursor:pointer; color:#94a3b8; padding:4px; }

        /* FORM */
        .form-grid { display:grid; grid-template-columns:1.4fr 1fr; gap:24px; }
        .form-group { margin-bottom:20px; }
        .form-group label { display:block; font-weight:700; font-size:13px; margin-bottom:8px; color:#1e293b; }
        .form-group label .req { color:#ef4444; }
        .form-control {
            width:100%; padding:12px 15px; border:1.5px solid #e2e8f0; border-radius:11px;
            font-size:14px; font-family:'Sora',sans-serif; background:#f8fafc;
            outline:none; transition:0.2s; color:#1e293b;
        }
        .form-control:focus { border-color:#6366f1; background:#fff; box-shadow:0 0 0 3px rgba(99,102,241,0.08); }
        .form-control.invalid { border-color:#ef4444!important; background:#fef2f2!important; }
        .err-hint { color:#ef4444; font-size:11px; margin-top:4px; display:none; font-weight:600; }
        .char-count { font-size:11px; color:#94a3b8; text-align:right; margin-top:3px; }

        /* AI row */
        .ai-row { display:flex; gap:8px; margin-top:8px; flex-wrap:wrap; align-items:center; }
        .ai-input {
            flex:1; padding:9px 12px; border:1.5px solid #e2e8f0; border-radius:9px;
            font-size:13px; font-family:'Sora',sans-serif; background:#f8fafc; outline:none;
            transition:0.2s;
        }
        .ai-input:focus { border-color:#6366f1; background:#fff; }
        .btn-ai {
            display:inline-flex; align-items:center; gap:6px;
            padding:9px 14px; background:#eef2ff; color:#4f46e5;
            border:1px solid #c7d2fe; border-radius:9px; font-size:12px;
            font-weight:700; cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            white-space:nowrap;
        }
        .btn-ai:hover { background:#e0e7ff; }
        .btn-ai:disabled { opacity:0.5; cursor:not-allowed; }
        .spin { animation:spin 1s linear infinite; display:none; }
        .btn-ai.loading .spin { display:inline; }
        .btn-ai.loading .ai-icon { display:none; }
        @keyframes spin { to { transform:rotate(360deg); } }

        /* Thumbnail upload */
        .thumb-zone {
            border:2px dashed #cbd5e1; border-radius:12px; padding:20px;
            text-align:center; cursor:pointer; transition:0.2s; background:#f8fafc;
            min-height:120px; display:flex; flex-direction:column;
            align-items:center; justify-content:center; overflow:hidden; position:relative;
        }
        .thumb-zone:hover { border-color:#6366f1; background:#eef2ff; }
        .thumb-zone.has-file { border-color:#22c55e; background:#f0fdf4; }
        .thumb-zone.invalid { border-color:#ef4444!important; background:#fef2f2!important; }
        .thumb-preview { width:100%; max-height:130px; object-fit:cover; border-radius:10px; display:none; }
        .thumb-preview.show { display:block; }

        /* Category grid */
        .cat-grid { display:grid; grid-template-columns:repeat(2,1fr); gap:8px; }
        .cat-btn {
            padding:10px 8px; border-radius:10px; border:2px solid #e2e8f0;
            background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s;
            font-family:'Sora',sans-serif; font-size:11px; font-weight:700; color:#475569;
        }
        .cat-btn:hover, .cat-btn.selected { border-color:#6366f1; background:#eef2ff; color:#4f46e5; }
        /* Category dropdown */
      .cat-select {
    padding:8px 14px; border-radius:30px; border:1.5px solid #e2e8f0;
    background:white; font-size:13px; font-weight:600; color:#64748b;
    font-family:'Sora',sans-serif; cursor:pointer; outline:none; transition:0.2s;
    appearance:none; background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2.5'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
    background-repeat:no-repeat; background-position:right 12px center; padding-right:32px;
}
.cat-select:focus { border-color:#6366f1; color:#6366f1; }
        /* Status toggle */
        .status-toggle { display:flex; gap:8px; }
        .status-opt {
            flex:1; padding:10px; border-radius:10px; border:2px solid #e2e8f0;
            background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-size:12px; font-weight:700;
        }
        .status-opt.sel-pending { border-color:#6366f1; background:#eef2ff; color:#4f46e5; }
        .status-opt.sel-draft { border-color:#94a3b8; background:#f1f5f9; color:#64748b; }

        /* Footer */
        .modal-footer { display:flex; gap:12px; margin-top:20px; }
        .btn-submit { background:linear-gradient(135deg,#6366f1,#8b5cf6); color:white; border:none; padding:13px 24px; border-radius:10px; font-weight:700; cursor:pointer; font-size:14px; font-family:'Sora',sans-serif; flex:1; transition:0.2s; }
        .btn-submit:hover { opacity:0.9; }
        .btn-cancel-modal { background:#f1f5f9; color:#475569; border:none; padding:13px 20px; border-radius:10px; font-weight:700; cursor:pointer; font-size:14px; font-family:'Sora',sans-serif; transition:0.2s; }
        .btn-cancel-modal:hover { background:#e2e8f0; }

        @media(max-width:768px) {
            .stats-grid { grid-template-columns:repeat(2,1fr); }
            .form-grid { grid-template-columns:1fr; }
            .main { padding:20px 16px; }
        }
    </style>
</head>
<body>
<div class="sidebar">
    <div>
        <div class="logo">
            <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="Logo">
            The Blog Hub
        </div>
        <div class="menu">
            <a href="${pageContext.request.contextPath}/author/dashboard" >
                <img src="${pageContext.request.contextPath}/assets/images/author/dashboard.png"> Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/author/write-blog">
                <img src="${pageContext.request.contextPath}/assets/images/author/writing.png"> Write Post
            </a>
            <a href="${pageContext.request.contextPath}/author/my-blogs" class="active">
                <img src="${pageContext.request.contextPath}/assets/images/author/blogging.png"> My Blogs
            </a>
            <a href="${pageContext.request.contextPath}/author/my-podcasts">
                <img src="${pageContext.request.contextPath}/assets/images/author/podcast.png"> Podcasts
            </a>
            <a href="${pageContext.request.contextPath}/author/my-resources">
                <img src="${pageContext.request.contextPath}/assets/images/author/resouces.png"> Resources
            </a>
            <a href="${pageContext.request.contextPath}/author/my_inquiries">
                <img src="${pageContext.request.contextPath}/assets/images/author/inquiries.png"> My Inquiries
            </a>
            <a href="${pageContext.request.contextPath}/author/profile">
                <img src="${pageContext.request.contextPath}/assets/images/author/profile.png"> Profile
            </a>
        </div>
    </div>
    <div class="footer-links">
        <div class="Home"><a href="${pageContext.request.contextPath}/author/home">Home</a></div>
        <div class="logout"><a href="${pageContext.request.contextPath}/author/logout">Logout</a></div>
    </div>
</div>

<div class="main">
    <div class="header">
        <div>
            <h1>My Blog Repository</h1>
            <p>Manage your articles — write, edit, and track performance.</p>
        </div>
        <a href="${pageContext.request.contextPath}/author/write-blog" class="write-btn">
            <i class="fa-solid fa-pen-nib"></i> + Write New Post
        </a>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="label">Total Blogs</div>
            <div class="value v-total">${fn:length(blogs)}</div>
        </div>
        <div class="stat-card">
            <div class="label">Published</div>
            <div class="value v-pub">
                <c:set var="pubCount" value="0"/>
                <c:forEach var="b" items="${blogs}"><c:if test="${b.status eq 'published'}"><c:set var="pubCount" value="${pubCount+1}"/></c:if></c:forEach>
                ${pubCount}
            </div>
        </div>
        <div class="stat-card">
            <div class="label">Pending</div>
            <div class="value v-pend">
                <c:set var="pendCount" value="0"/>
                <c:forEach var="b" items="${blogs}"><c:if test="${b.status eq 'pending'}"><c:set var="pendCount" value="${pendCount+1}"/></c:if></c:forEach>
                ${pendCount}
            </div>
        </div>
        <div class="stat-card">
            <div class="label">Drafts</div>
            <div class="value v-draft">
                <c:set var="draftCount" value="0"/>
                <c:forEach var="b" items="${blogs}"><c:if test="${b.status eq 'draft'}"><c:set var="draftCount" value="${draftCount+1}"/></c:if></c:forEach>
                ${draftCount}
            </div>
        </div>
    </div>

    <!-- Tabs -->
    <!-- my_blogs.jsp — replace the tab-bar div -->
<div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;margin-bottom:22px;">
    <div class="tab-bar" style="margin-bottom:0;">
        <button class="tab active" onclick="filterBlogs('all',this)">All</button>
        <button class="tab" onclick="filterBlogs('published',this)">✅ Published</button>
        <button class="tab" onclick="filterBlogs('pending',this)">⏳ Pending</button>
        <button class="tab" onclick="filterBlogs('draft',this)">📝 Draft</button>
        <button class="tab" onclick="filterBlogs('rejected',this)">❌ Rejected</button>
    </div>
    <select class="cat-select" id="catFilter" onchange="filterBlogs(null,null)">
        <option value="">All Categories</option>
        <option>Technology</option>
        <option>AI / ML</option>
        <option>Design</option>
        <option>Lifestyle</option>
        <option>Startup</option>
        <option>Business</option>
        <option>Travel</option>
        <option>Fitness</option>
        <option>DevOps</option>
    </select>
</div>

    <!-- Blog List -->
    <div class="blog-list">
        <c:choose>
            <c:when test="${empty blogs}">
                <div class="empty">
                    <i class="fa-solid fa-pen-to-square"></i>
                    <p>No blogs yet. Start writing!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="blog" items="${blogs}">
                    <div class="blog-row" id="row-${blog.id}" data-status="${blog.status}" data-category="${blog.category}" >
                        <c:choose>
                            <c:when test="${not empty blog.thumbnail}">
                                <img class="blog-thumb" src="${pageContext.request.contextPath}/${blog.thumbnail}" alt="${blog.title}" onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                                <div class="blog-thumb-placeholder" style="display:none;"><i class="fa-solid fa-image"></i></div>
                            </c:when>
                            <c:otherwise>
                                <div class="blog-thumb-placeholder"><i class="fa-solid fa-image"></i></div>
                            </c:otherwise>
                        </c:choose>

                        <div class="blog-info">
                            <div class="blog-title-row">
                                <span class="blog-title">${blog.title}</span>
                                <span class="badge badge-${blog.status}">${blog.status}</span>
                            </div>
                            <div class="blog-excerpt">${blog.excerpt}</div>
                            <div class="blog-meta">
                                <div class="meta-item"><i class="fa-regular fa-calendar"></i> <fmt:formatDate value="${blog.createdAt}" pattern="MMM dd, yyyy"/></div>
                                <div class="meta-item"><i class="fa-solid fa-eye"></i> ${blog.views} views</div>
                                <div class="meta-item"><i class="fa-solid fa-heart"></i> ${blog.likes}</div>
                                <div class="meta-item"><i class="fa-solid fa-tag"></i> ${blog.category}</div>
                            </div>
                        </div>

                        <div class="blog-actions">
                            <button class="btn-act btn-view"
                                onclick="viewMyBlog(
                                    '${blog.id}',
                                    '${fn:escapeXml(blog.title)}',
                                    '${blog.category}',
                                    '${blog.status}',
                                    ${blog.views},
                                    '${not empty blog.thumbnail ? blog.thumbnail : ""}',
                                    '${not empty blog.videoFile ? blog.videoFile : ""}',
                                    '${not empty blog.videoUrl ? blog.videoUrl : ""}',
                                    '${not empty blog.galleryImages ? fn:escapeXml(blog.galleryImages) : ""}'
                                )">
                                <i class="fa-regular fa-eye"></i> View
                            </button>
                            <a href="${pageContext.request.contextPath}/author/write-blog?id=${blog.id}" class="btn-act btn-edit">
                                <i class="fa-solid fa-pen"></i> Edit
                            </a>
                            <button class="btn-act btn-delete" onclick="confirmDelete(${blog.id})">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </div>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%-- ══ VIEW BLOG MODAL (Author) ══ --%>
<div id="myViewModal" class="view-modal-overlay">
    <div class="view-modal-box">
        <button class="view-modal-close" onclick="closeMyViewModal()">✕</button>
        <img id="myModalThumb" class="view-modal-thumb" src="" alt="" style="display:none;"
             onerror="this.style.display='none'">
        <div class="view-modal-body">
            <div class="view-modal-title" id="myModalTitle"></div>
            <div class="view-modal-meta" id="myModalMeta"></div>
            <div class="view-modal-content" id="myModalContent">
                <i class="fa-solid fa-spinner"></i> Loading...
            </div>
            <div id="myModalVideo" class="view-modal-section" style="display:none;">
                <div class="view-modal-section-title">🎬 Video</div>
                <div class="view-modal-video" id="myModalVideoInner"></div>
            </div>
            <div id="myModalGallery" class="view-modal-section" style="display:none;">
                <div class="view-modal-section-title">🖼️ Gallery</div>
                <div class="view-modal-gallery" id="myModalGalleryInner"></div>
            </div>
        </div>
    </div>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';

    function viewMyBlog(id, title, category, status, views, thumb, videoFile, videoUrl, galleryImages) {
        document.getElementById('myModalTitle').textContent = title;
        document.getElementById('myModalMeta').innerHTML =
            '<span>🗂️ ' + category + '</span>' +
            '<span><span class="badge badge-' + status + '">' + status + '</span></span>' +
            '<span>👁️ ' + views + ' views</span>';

        const img = document.getElementById('myModalThumb');
        if (thumb) { img.src = CTX + '/' + thumb; img.style.display = 'block'; }
        else { img.style.display = 'none'; }

        document.getElementById('myModalContent').innerHTML = '<i class="fa-solid fa-spinner"></i> Loading...';
        document.getElementById('myViewModal').classList.add('open');

        // Load blog content
        fetch(CTX + '/author/get-blog-content?id=' + id)
        .then(r => r.text())
        .then(content => {
            document.getElementById('myModalContent').innerHTML = content || '(No content)';
        })
        .catch(() => { document.getElementById('myModalContent').textContent = '(Could not load content)'; });

        // Video
        const videoSec = document.getElementById('myModalVideo');
        const videoInner = document.getElementById('myModalVideoInner');
        videoInner.innerHTML = '';
        if (videoFile) {
            videoSec.style.display = 'block';
            videoInner.innerHTML = '<video controls><source src="' + CTX + '/' + videoFile + '">Your browser does not support video.</video>';
        } else if (videoUrl) {
            videoSec.style.display = 'block';
            // Convert watch URL to embed
            let embedUrl = videoUrl.replace('watch?v=', 'embed/');
            videoInner.innerHTML = '<iframe src="' + embedUrl + '" frameborder="0" allowfullscreen style="height:320px;"></iframe>';
        } else {
            videoSec.style.display = 'none';
        }

        // Gallery
        const gallerySec = document.getElementById('myModalGallery');
        const galleryInner = document.getElementById('myModalGalleryInner');
        galleryInner.innerHTML = '';
        if (galleryImages && galleryImages.trim() !== '') {
            gallerySec.style.display = 'block';
            galleryImages.split(',').forEach(function(imgPath) {
                imgPath = imgPath.trim();
                if (imgPath) {
                    var el = document.createElement('img');
                    el.src = CTX + '/' + imgPath;
                    el.alt = 'Gallery Image';
                    el.onerror = function() { this.style.display='none'; };
                    galleryInner.appendChild(el);
                }
            });
        } else {
            gallerySec.style.display = 'none';
        }
    }

    function closeMyViewModal() {
        document.getElementById('myViewModal').classList.remove('open');
        document.getElementById('myModalContent').innerHTML = '';
    }
    document.getElementById('myViewModal').addEventListener('click', function(e) {
        if (e.target === this) closeMyViewModal();
    });


    function filterBlogs(status, btn) {
        if (status !== null) {
            _activeStatus = status;
            document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
            if (btn) btn.classList.add('active');
        }
        const cat = document.getElementById('catFilter').value;
        document.querySelectorAll('.blog-row').forEach(row => {
            const statusMatch = _activeStatus === 'all' || row.dataset.status === _activeStatus;
            const catMatch    = !cat || row.dataset.category === cat;
            row.classList.toggle('hidden', !(statusMatch && catMatch));
        });
    }

    function confirmDelete(id) {
        Swal.fire({
            title:'Delete Blog?', text:'This cannot be undone.',
            icon:'warning', showCancelButton:true,
            confirmButtonColor:'#ef4444', confirmButtonText:'Delete'
        }).then(r => {
            if (r.isConfirmed) {
                fetch(CTX + '/author/delete-blog?id=' + id, { method:'GET' })
                .then(res => res.text())
                .then(data => {
                    if (data === 'success') {
                        document.getElementById('row-' + id).remove();
                        Swal.fire('Deleted!', '', 'success');
                    }
                });
            }
        });
    }
</script>
</body>
</html>
