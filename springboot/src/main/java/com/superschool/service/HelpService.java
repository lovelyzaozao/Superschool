package com.superschool.service;

import com.superschool.dto.*;
import com.superschool.entity.Help;
import com.superschool.entity.HelpComment;
import com.superschool.entity.HelpFavorite;
import com.superschool.entity.HelpLike;
import com.superschool.entity.User;
import com.superschool.repository.HelpCommentRepository;
import com.superschool.repository.HelpFavoriteRepository;
import com.superschool.repository.HelpLikeRepository;
import com.superschool.repository.HelpRepository;
import com.superschool.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class HelpService {

    private final HelpRepository helpRepository;
    private final HelpCommentRepository helpCommentRepository;
    private final HelpLikeRepository helpLikeRepository;
    private final HelpFavoriteRepository helpFavoriteRepository;
    private final UserRepository userRepository;

    public HelpService(HelpRepository helpRepository,
                       HelpCommentRepository helpCommentRepository,
                       HelpLikeRepository helpLikeRepository,
                       HelpFavoriteRepository helpFavoriteRepository,
                       UserRepository userRepository) {
        this.helpRepository = helpRepository;
        this.helpCommentRepository = helpCommentRepository;
        this.helpLikeRepository = helpLikeRepository;
        this.helpFavoriteRepository = helpFavoriteRepository;
        this.userRepository = userRepository;
    }

    public List<HelpVO> listAll(Long userId) {
        List<Help> helps = helpRepository.findAllByOrderByCreateTimeDesc();
        List<HelpVO> result = new ArrayList<>();
        for (Help h : helps) {
            long commentCount = helpCommentRepository.countByHelpId(h.getId());
            HelpVO vo = HelpVO.from(h, commentCount);
            userRepository.findById(h.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
            if (userId != null) {
                vo.setHasLiked(helpLikeRepository.existsByHelpIdAndUserId(h.getId(), userId));
                vo.setHasFavorited(helpFavoriteRepository.existsByHelpIdAndUserId(h.getId(), userId));
            }
            result.add(vo);
        }
        return result;
    }

    public List<HelpVO> listByCreatorId(Long creatorId, Long userId) {
        List<Help> helps = helpRepository.findByCreatorIdOrderByCreateTimeDesc(creatorId);
        List<HelpVO> result = new ArrayList<>();
        for (Help h : helps) {
            long commentCount = helpCommentRepository.countByHelpId(h.getId());
            HelpVO vo = HelpVO.from(h, commentCount);
            userRepository.findById(h.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
            if (userId != null) {
                vo.setHasLiked(helpLikeRepository.existsByHelpIdAndUserId(h.getId(), userId));
                vo.setHasFavorited(helpFavoriteRepository.existsByHelpIdAndUserId(h.getId(), userId));
            }
            result.add(vo);
        }
        return result;
    }

    public Optional<HelpVO> getById(Long id, Long userId) {
        return helpRepository.findById(id).map(h -> {
            long commentCount = helpCommentRepository.countByHelpId(h.getId());
            HelpVO vo = HelpVO.from(h, commentCount);
            userRepository.findById(h.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
            if (userId != null) {
                vo.setHasLiked(helpLikeRepository.existsByHelpIdAndUserId(h.getId(), userId));
                vo.setHasFavorited(helpFavoriteRepository.existsByHelpIdAndUserId(h.getId(), userId));
            }
            return vo;
        });
    }

    @Transactional
    public HelpVO create(CreateHelpRequest request) {
        userRepository.findById(request.getCreatorId())
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        Help help = new Help();
        help.setTitle(request.getTitle());
        help.setContent(request.getContent());
        help.setImageUrl(request.getImageBase64());
        help.setCreatorId(request.getCreatorId());
        help = helpRepository.save(help);
        return HelpVO.from(help, 0);
    }

    /**
     * 点赞/取消点赞：每位用户只能点一次赞，再次点击则取消
     */
    @Transactional
    public LikeResult toggleLike(Long helpId, Long userId) {
        if (userId == null) {
            throw new RuntimeException("请先登录");
        }
        Help help = helpRepository.findById(helpId)
                .orElseThrow(() -> new RuntimeException("求助信息不存在"));
        boolean alreadyLiked = helpLikeRepository.existsByHelpIdAndUserId(helpId, userId);
        if (alreadyLiked) {
            helpLikeRepository.deleteByHelpIdAndUserId(helpId, userId);
            help.setLikeCount(Math.max(0, help.getLikeCount() - 1));
            helpRepository.save(help);
            return new LikeResult(help.getLikeCount(), false);
        } else {
            HelpLike like = new HelpLike();
            like.setHelpId(helpId);
            like.setUserId(userId);
            helpLikeRepository.save(like);
            help.setLikeCount(help.getLikeCount() + 1);
            helpRepository.save(help);
            return new LikeResult(help.getLikeCount(), true);
        }
    }

    /**
     * 收藏/取消收藏：每位用户只能收藏一次，再次点击则取消
     */
    @Transactional
    public FavoriteResult toggleFavorite(Long helpId, Long userId) {
        if (userId == null) {
            throw new RuntimeException("请先登录");
        }
        Help help = helpRepository.findById(helpId)
                .orElseThrow(() -> new RuntimeException("求助信息不存在"));
        boolean alreadyFav = helpFavoriteRepository.existsByHelpIdAndUserId(helpId, userId);
        if (alreadyFav) {
            helpFavoriteRepository.deleteByHelpIdAndUserId(helpId, userId);
            help.setFavoriteCount(Math.max(0, help.getFavoriteCount() - 1));
            helpRepository.save(help);
            return new FavoriteResult(help.getFavoriteCount(), false);
        } else {
            HelpFavorite fav = new HelpFavorite();
            fav.setHelpId(helpId);
            fav.setUserId(userId);
            helpFavoriteRepository.save(fav);
            help.setFavoriteCount(help.getFavoriteCount() + 1);
            helpRepository.save(help);
            return new FavoriteResult(help.getFavoriteCount(), true);
        }
    }

    /**
     * 转发：求助信息转发数 +1
     */
    @Transactional
    public long incrementShare(Long helpId) {
        Help help = helpRepository.findById(helpId)
                .orElseThrow(() -> new RuntimeException("求助信息不存在"));
        help.setShareCount(help.getShareCount() + 1);
        helpRepository.save(help);
        return help.getShareCount();
    }

    public List<HelpCommentVO> getComments(Long helpId) {
        List<HelpComment> comments = helpCommentRepository.findByHelpIdOrderByCreateTimeAsc(helpId);
        List<HelpCommentVO> result = new ArrayList<>();
        for (HelpComment c : comments) {
            String userName = userRepository.findById(c.getUserId())
                    .map(User::getName)
                    .orElse("匿名");
            result.add(HelpCommentVO.from(c, userName));
        }
        return result;
    }

    @Transactional
    public HelpCommentVO addComment(Long helpId, AddHelpCommentRequest request) {
        if (helpRepository.findById(helpId).isEmpty()) {
            throw new RuntimeException("求助信息不存在");
        }
        userRepository.findById(request.getUserId())
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        HelpComment comment = new HelpComment();
        comment.setHelpId(helpId);
        comment.setUserId(request.getUserId());
        comment.setContent(request.getContent());
        comment = helpCommentRepository.save(comment);
        String userName = userRepository.findById(comment.getUserId())
                .map(User::getName)
                .orElse("匿名");
        return HelpCommentVO.from(comment, userName);
    }

    /**
     * 删除评论：本人可删自己的评论，管理员可删任意评论
     */
    @Transactional
    public void deleteComment(Long helpId, Long commentId, Long operatorUserId) {
        User operator = userRepository.findById(operatorUserId)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        HelpComment comment = helpCommentRepository.findById(commentId)
                .orElseThrow(() -> new RuntimeException("评论不存在"));
        if (!comment.getHelpId().equals(helpId)) {
            throw new RuntimeException("评论不属于该求助");
        }
        boolean isAdmin = operator.getRole() == User.Role.ADMIN;
        boolean isOwner = comment.getUserId().equals(operatorUserId);
        if (!isAdmin && !isOwner) {
            throw new RuntimeException("无权删除该评论");
        }
        helpCommentRepository.delete(comment);
    }

    /**
     * 当前用户点赞过的求助列表（按点赞时间倒序）
     */
    public List<HelpVO> listLikedByUserId(Long userId) {
        if (userId == null) return new ArrayList<>();
        List<HelpLike> likes = helpLikeRepository.findByUserIdOrderByCreateTimeDesc(userId);
        List<HelpVO> result = new ArrayList<>();
        for (HelpLike like : likes) {
            helpRepository.findById(like.getHelpId()).ifPresent(h -> {
                long commentCount = helpCommentRepository.countByHelpId(h.getId());
                HelpVO vo = HelpVO.from(h, commentCount);
                userRepository.findById(h.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
                vo.setHasLiked(true);
                vo.setHasFavorited(helpFavoriteRepository.existsByHelpIdAndUserId(h.getId(), userId));
                result.add(vo);
            });
        }
        return result;
    }

    /**
     * 当前用户收藏过的求助列表（按收藏时间倒序）
     */
    public List<HelpVO> listFavoritedByUserId(Long userId) {
        if (userId == null) return new ArrayList<>();
        List<HelpFavorite> favs = helpFavoriteRepository.findByUserIdOrderByCreateTimeDesc(userId);
        List<HelpVO> result = new ArrayList<>();
        for (HelpFavorite fav : favs) {
            helpRepository.findById(fav.getHelpId()).ifPresent(h -> {
                long commentCount = helpCommentRepository.countByHelpId(h.getId());
                HelpVO vo = HelpVO.from(h, commentCount);
                userRepository.findById(h.getCreatorId()).ifPresent(u -> vo.setCreatorName(u.getName()));
                vo.setHasLiked(helpLikeRepository.existsByHelpIdAndUserId(h.getId(), userId));
                vo.setHasFavorited(true);
                result.add(vo);
            });
        }
        return result;
    }

    /**
     * 删除求助信息：仅管理员可删
     */
    @Transactional
    public void deleteHelp(Long helpId, Long operatorUserId) {
        User operator = userRepository.findById(operatorUserId)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        if (operator.getRole() != User.Role.ADMIN) {
            throw new RuntimeException("仅管理员可删除求助信息");
        }
        Help help = helpRepository.findById(helpId)
                .orElseThrow(() -> new RuntimeException("求助信息不存在"));
        helpCommentRepository.deleteByHelpId(helpId);
        helpRepository.delete(help);
    }
}
